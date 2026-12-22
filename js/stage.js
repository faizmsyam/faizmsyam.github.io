'use strict';

/**
 * Draws sheets on a transparent WebGL canvas that sits on top of the page.
 *
 * The desk itself is never drawn. Only shadow and light are, so text in the page underneath is
 * shaded by the paper lying on it. At z = 0 one unit is exactly one CSS pixel.
 */
const Stage = (() => {
  const CAMERA = 1700; // distance from the desk to the eye
  const TALLEST = 1300; // top of the visible volume: sheets drop in from here
  const SHADOW_MARGIN = 220;

  const COMMON = `#version 300 es
    precision highp float;
    precision highp int;
    precision highp sampler2D;
    uniform vec2 u_size;
    uniform vec3 u_lamp;
    uniform float u_margin;

    // Where the shadow of a point lands on the desk.
    vec2 shadowOf(vec3 p) {
      return u_lamp.xy + (p.xy - u_lamp.xy) * u_lamp.z / (u_lamp.z - p.z);
    }
    vec2 toMap(vec2 desk) {
      return (desk + u_margin) / (u_size + 2. * u_margin);
    }`;

  const DEPTH_VERTEX = `${COMMON}
    layout(location = 0) in vec3 a_position;
    layout(location = 2) in vec2 a_uv;
    out vec2 v_uv;
    void main() {
      v_uv = a_uv;
      gl_Position = vec4(toMap(shadowOf(a_position)) * 2. - 1., 1. - 2. * a_position.z / ${TALLEST.toFixed(1)}, 1.);
    }`;

  const DEPTH_FRAGMENT = `${COMMON}
    uniform sampler2D u_front;
    in vec2 v_uv;
    void main() {
      if (texture(u_front, v_uv).a < .5) discard;
    }`;

  const LIGHTING = `
    uniform sampler2D u_shadow;
    uniform float u_top;
    uniform float u_softness;
    uniform float u_night;
    uniform float u_reach;
    uniform float u_blinds;
    uniform float u_pixel;

    float noise() {
      return fract(52.9829189 * fract(dot(floor(gl_FragCoord.xy), vec2(.06711056, .00583715))));
    }

    float heightAt(vec2 desk) {
      return (1. - texture(u_shadow, toMap(desk)).r) * ${TALLEST.toFixed(1)};
    }

    // x: direct light that arrives, y: how open the point is to the rest of the room.
    vec2 arriving(vec3 p) {
      vec2 at = shadowOf(p);
      float spread = max((u_top - p.z) * u_softness, 1.5);
      float turn = noise() * 6.2831853;
      float blockers = 0., height = 0.;
      for (int i = 0; i < 12; i++) {
        float r = sqrt((float(i) + .5) / 12.), a = float(i) * 2.3999632 + turn;
        float h = heightAt(at + vec2(cos(a), sin(a)) * r * (spread + 5.));
        if (h > p.z + 1.) { blockers += 1.; height += h; }
      }
      if (blockers < .5) return vec2(1.);
      float radius = clamp((height / blockers - p.z) * u_softness, .9, spread);
      float lit = 0., open = 0.;
      for (int i = 0; i < 20; i++) {
        float r = sqrt((float(i) + .5) / 20.), a = float(i) * 2.3999632 + turn;
        vec2 d = vec2(cos(a), sin(a)) * r;
        lit += step(heightAt(at + d * radius), p.z + 1.);
        open += step(heightAt(at + d * (radius + 9.)), p.z + 1.);
      }
      return vec2(lit, open) / 20.;
    }

    // Morning light through a louvred window: bright bands with soft edges.
    float blinds(vec2 desk) {
      vec2 d = desk - vec2(u_size.x * .5, u_size.y * .42);
      vec2 q = vec2(d.x * .93 + d.y * .37, d.y * .93 - d.x * .37);
      float band = abs(fract(q.y / 92.) - .5) * 92.;
      float slat = smoothstep(5., 17., band);
      float w = u_size.x;
      float frame = smoothstep(-w * .33, -w * .27, q.x) * smoothstep(w * .56, w * .5, q.x);
      float mullion = smoothstep(4., 14., abs(q.x - w * .12));
      return mix(1., slat * frame * mullion, u_blinds);
    }

    vec3 key(vec2 desk) {
      vec2 d = (desk - u_lamp.xy - vec2(0., 260.)) / u_reach;
      float pool = 1. / (1. + .8 * dot(d, d));
      return mix(vec3(1., .985, .95) * mix(.5, 1., blinds(desk)), vec3(1.16, .93, .7) * pool, u_night);
    }`;

  const SHEET_VERTEX = `${COMMON}
    layout(location = 0) in vec3 a_position;
    layout(location = 1) in vec3 a_normal;
    layout(location = 2) in vec2 a_uv;
    out vec3 v_position;
    out vec3 v_normal;
    out vec2 v_uv;
    void main() {
      v_position = a_position;
      v_normal = a_normal;
      v_uv = a_uv;
      float w = (${CAMERA.toFixed(1)} - a_position.z) / ${CAMERA.toFixed(1)};
      vec2 centered = (a_position.xy - u_size * .5) / (u_size * .5);
      float depth = 1. - 2. * (a_position.z + 40.) / ${(TALLEST + 80).toFixed(1)};
      gl_Position = vec4(centered.x, -centered.y, depth * w, w);
    }`;

  const SHEET_FRAGMENT = `${COMMON}
    ${LIGHTING}
    uniform sampler2D u_front;
    uniform vec3 u_paper;
    uniform float u_fade;
    uniform vec4 u_dissolve;
    in vec3 v_position;
    in vec3 v_normal;
    in vec2 v_uv;
    out vec4 color;

    float hash(vec2 p) {
      return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
    }

    void main() {
      vec4 ink = texture(u_front, v_uv);
      if (ink.a < .5) discard;
      vec3 n = normalize(v_normal);
      vec3 surface = ink.rgb;
      if (!gl_FrontFacing) {
        n = -n;
        surface = mix(u_paper, u_paper * ink.rgb, .1); // print shows faintly through the back
      }
      vec3 toLamp = normalize(u_lamp - v_position);
      float facing = dot(n, toLamp);
      float straight = toLamp.z;
      vec2 light = arriving(v_position);
      float direct = max(facing, 0.) * light.x;
      float through = max(-facing, 0.) * .35;
      vec3 room = mix(vec3(.40, .44, .50), vec3(.10, .105, .13), u_night) * mix(.72, 1., light.y);
      vec3 lamp = key(shadowOf(v_position)) * mix(.60, .98, u_night) / straight;
      vec3 lit = surface * (room * (.55 + .45 * n.z) + lamp * (direct + through));

      // Digitised paper breaks into squares that drift towards the app.
      if (u_dissolve.x > 0.) {
        vec2 grid = floor(v_uv * vec2(14., 14. * u_dissolve.w));
        float order = hash(grid) * .6 + v_uv.y * .4;
        if (order < u_dissolve.x * 1.05 - .05) discard;
        float edge = smoothstep(u_dissolve.x * 1.05 + .22, u_dissolve.x * 1.05, order);
        lit = mix(lit, u_paper, edge * .9);
      }
      color = vec4(pow(clamp(lit, 0., 1.), vec3(1. / 2.2)), 1.) * u_fade;
    }`;

  const DESK_VERTEX = `${COMMON}
    out vec2 v_desk;
    void main() {
      vec2 corner = vec2(gl_VertexID & 1, gl_VertexID >> 1);
      v_desk = corner * u_size;
      gl_Position = vec4(corner.x * 2. - 1., 1. - corner.y * 2., .9999, 1.);
    }`;

  const DESK_FRAGMENT = `${COMMON}
    ${LIGHTING}
    in vec2 v_desk;
    out vec4 color;
    void main() {
      vec2 light = arriving(vec3(v_desk, 0.));
      float dark = (1. - light.x) * .40 + (1. - light.y) * .16;
      float window = (1. - blinds(v_desk)) * .105;
      float day = 1. - (1. - dark) * (1. - window);
      vec4 morning = vec4(vec3(.075, .13, .24) * day, day);
      float gloom = (1. - light.x) * .55 + (1. - light.y) * .2;
      vec3 glow = key(v_desk) * .15 * light.x;
      color = mix(morning, vec4(glow, gloom), u_night);
      color.rgb += (noise() - .5) / 255.; // hides banding in the wide gradients
    }`;

  class Stage {
    static supported() {
      const probe = document.createElement('canvas');
      return Boolean(probe.getContext('webgl2'));
    }

    constructor(canvas, { shadowSize = 1536 } = {}) {
      this.canvas = canvas;
      this.shadowSize = shadowSize;
      this.items = [];
      this.width = 1;
      this.height = 1;
      this.ratio = 1;
      this.night = 0;
      this.blinds = 1;
      this.lampX = null;
      this.gl = canvas.getContext('webgl2', {
        alpha: true,
        antialias: true,
        premultipliedAlpha: true,
        powerPreference: 'low-power',
      });
      if (!this.gl) throw new Error('WebGL 2 is not available');
      this.lost = false;
      this.onRestore = null;
      canvas.addEventListener('webglcontextlost', (event) => {
        event.preventDefault();
        this.lost = true;
      });
      canvas.addEventListener('webglcontextrestored', () => {
        this.lost = false;
        this.setUp();
        for (const item of this.items) this.upload(item);
        this.onRestore?.();
      });
      this.setUp();
    }

    setUp() {
      const { gl } = this;
      this.programs = {
        depth: this.program(DEPTH_VERTEX, DEPTH_FRAGMENT),
        sheet: this.program(SHEET_VERTEX, SHEET_FRAGMENT),
        desk: this.program(DESK_VERTEX, DESK_FRAGMENT),
      };
      this.grids = new Map();
      this.empty = gl.createVertexArray();
      this.shadow = gl.createTexture();
      gl.bindTexture(gl.TEXTURE_2D, this.shadow);
      gl.texStorage2D(gl.TEXTURE_2D, 1, gl.DEPTH_COMPONENT24, this.shadowSize, this.shadowSize);
      for (const side of [gl.TEXTURE_MIN_FILTER, gl.TEXTURE_MAG_FILTER]) gl.texParameteri(gl.TEXTURE_2D, side, gl.NEAREST);
      for (const side of [gl.TEXTURE_WRAP_S, gl.TEXTURE_WRAP_T]) gl.texParameteri(gl.TEXTURE_2D, side, gl.CLAMP_TO_EDGE);
      this.target = gl.createFramebuffer();
      gl.bindFramebuffer(gl.FRAMEBUFFER, this.target);
      gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.DEPTH_ATTACHMENT, gl.TEXTURE_2D, this.shadow, 0);
      gl.bindFramebuffer(gl.FRAMEBUFFER, null);
      this.anisotropy = gl.getExtension('EXT_texture_filter_anisotropic');
      gl.enable(gl.DEPTH_TEST);
      gl.clearColor(0, 0, 0, 0);
    }

    program(vertex, fragment) {
      const { gl } = this;
      const program = gl.createProgram();
      for (const [type, source] of [[gl.VERTEX_SHADER, vertex], [gl.FRAGMENT_SHADER, fragment]]) {
        const shader = gl.createShader(type);
        gl.shaderSource(shader, source);
        gl.compileShader(shader);
        gl.attachShader(program, shader);
        gl.deleteShader(shader);
      }
      gl.linkProgram(program);
      if (!gl.getProgramParameter(program, gl.LINK_STATUS) && !gl.isContextLost()) {
        const logs = gl.getAttachedShaders(program).map((shader) => gl.getShaderInfoLog(shader)).join('\n');
        throw new Error(`Shader failed: ${gl.getProgramInfoLog(program)}\n${logs}`);
      }
      const uniforms = {};
      const total = gl.getProgramParameter(program, gl.ACTIVE_UNIFORMS);
      for (let i = 0; i < total; i++) {
        const { name } = gl.getActiveUniform(program, i);
        uniforms[name] = gl.getUniformLocation(program, name);
      }
      return { program, uniforms };
    }

    /** Index and texture coordinates are shared by every sheet with the same grid. */
    grid(columns, rows) {
      const id = `${columns}x${rows}`;
      if (this.grids.has(id)) return this.grids.get(id);
      const { gl } = this;
      const uv = new Float32Array(columns * rows * 2);
      const index = new Uint16Array((columns - 1) * (rows - 1) * 6);
      let k = 0;
      for (let r = 0; r < rows; r++) {
        for (let c = 0; c < columns; c++) {
          const i = r * columns + c;
          uv[i * 2] = c / (columns - 1);
          uv[i * 2 + 1] = r / (rows - 1);
          if (c < columns - 1 && r < rows - 1) {
            index.set([i, i + columns, i + 1, i + 1, i + columns, i + columns + 1], k);
            k += 6;
          }
        }
      }
      const grid = { uv: gl.createBuffer(), index: gl.createBuffer(), length: index.length };
      gl.bindVertexArray(null);
      gl.bindBuffer(gl.ARRAY_BUFFER, grid.uv);
      gl.bufferData(gl.ARRAY_BUFFER, uv, gl.STATIC_DRAW);
      gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, grid.index);
      gl.bufferData(gl.ELEMENT_ARRAY_BUFFER, index, gl.STATIC_DRAW);
      this.grids.set(id, grid);
      return grid;
    }

    add(sheet, picture, { paper = [1, 1, 1] } = {}) {
      const item = {
        sheet,
        picture,
        paper,
        fade: 1,
        dissolve: 0,
        vertices: new Float32Array(sheet.count * 6),
      };
      this.upload(item);
      this.items.push(item);
      return item;
    }

    upload(item) {
      const { gl } = this;
      const { sheet } = item;
      item.grid = this.grid(sheet.columns, sheet.rows);
      item.buffer = gl.createBuffer();
      item.vao = gl.createVertexArray();
      gl.bindVertexArray(item.vao);
      gl.bindBuffer(gl.ARRAY_BUFFER, item.buffer);
      gl.bufferData(gl.ARRAY_BUFFER, item.vertices.byteLength, gl.DYNAMIC_DRAW);
      gl.enableVertexAttribArray(0);
      gl.vertexAttribPointer(0, 3, gl.FLOAT, false, 24, 0);
      gl.enableVertexAttribArray(1);
      gl.vertexAttribPointer(1, 3, gl.FLOAT, false, 24, 12);
      gl.bindBuffer(gl.ARRAY_BUFFER, item.grid.uv);
      gl.enableVertexAttribArray(2);
      gl.vertexAttribPointer(2, 2, gl.FLOAT, false, 0, 0);
      gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, item.grid.index);
      gl.bindVertexArray(null);
      item.texture = gl.createTexture();
      this.paint(item, item.picture);
    }

    /** Replaces what is printed on a sheet. */
    paint(item, picture) {
      const { gl } = this;
      item.picture = picture;
      gl.bindTexture(gl.TEXTURE_2D, item.texture);
      gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL, false);
      gl.texImage2D(gl.TEXTURE_2D, 0, gl.SRGB8_ALPHA8, gl.RGBA, gl.UNSIGNED_BYTE, picture);
      gl.generateMipmap(gl.TEXTURE_2D);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR_MIPMAP_LINEAR);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
      if (this.anisotropy) gl.texParameterf(gl.TEXTURE_2D, this.anisotropy.TEXTURE_MAX_ANISOTROPY_EXT, 8);
    }

    remove(item) {
      const { gl } = this;
      this.items.splice(this.items.indexOf(item), 1);
      gl.deleteTexture(item.texture);
      gl.deleteBuffer(item.buffer);
      gl.deleteVertexArray(item.vao);
    }

    resize(width, height, ratio) {
      this.width = width;
      this.height = height;
      this.ratio = ratio;
      this.canvas.width = Math.round(width * ratio);
      this.canvas.height = Math.round(height * ratio);
    }

    light() {
      const sun = [this.width * 0.5 - 2600, this.height * 0.5 - 3300, 4600];
      const lamp = [this.lampX ?? this.width * 0.7, -120, 980];
      return sun.map((value, i) => value + (lamp[i] - value) * this.night);
    }

    render() {
      const { gl, items, programs } = this;
      if (this.lost) return;
      const lamp = this.light();
      let top = 12;
      for (const item of items) {
        const { position, normal, count } = item.sheet;
        const { vertices } = item;
        for (let i = 0, k = 0; i < count; i++) {
          const z = position[i * 3 + 2];
          if (z > top) top = z;
          vertices[k++] = position[i * 3];
          vertices[k++] = position[i * 3 + 1];
          vertices[k++] = z;
          vertices[k++] = normal[i * 3];
          vertices[k++] = normal[i * 3 + 1];
          vertices[k++] = normal[i * 3 + 2];
        }
        gl.bindBuffer(gl.ARRAY_BUFFER, item.buffer);
        gl.bufferSubData(gl.ARRAY_BUFFER, 0, vertices);
      }

      const shared = (uniforms) => {
        gl.uniform2f(uniforms.u_size, this.width, this.height);
        gl.uniform3fv(uniforms.u_lamp, lamp);
        gl.uniform1f(uniforms.u_margin, SHADOW_MARGIN);
      };

      gl.bindFramebuffer(gl.FRAMEBUFFER, this.target);
      gl.viewport(0, 0, this.shadowSize, this.shadowSize);
      gl.clear(gl.DEPTH_BUFFER_BIT);
      gl.useProgram(programs.depth.program);
      shared(programs.depth.uniforms);
      gl.activeTexture(gl.TEXTURE0);
      gl.uniform1i(programs.depth.uniforms.u_front, 0);
      for (const item of items) {
        if (item.fade < 0.5 || item.dissolve > 0.6) continue;
        gl.bindTexture(gl.TEXTURE_2D, item.texture);
        gl.bindVertexArray(item.vao);
        gl.drawElements(gl.TRIANGLES, item.grid.length, gl.UNSIGNED_SHORT, 0);
      }

      gl.bindFramebuffer(gl.FRAMEBUFFER, null);
      gl.viewport(0, 0, this.canvas.width, this.canvas.height);
      gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);
      gl.activeTexture(gl.TEXTURE1);
      gl.bindTexture(gl.TEXTURE_2D, this.shadow);
      gl.activeTexture(gl.TEXTURE0);
      for (const { program, uniforms } of [programs.desk, programs.sheet]) {
        gl.useProgram(program);
        shared(uniforms);
        gl.uniform1i(uniforms.u_shadow, 1);
        gl.uniform1f(uniforms.u_top, top);
        gl.uniform1f(uniforms.u_softness, 0.26 + 0.2 * this.night);
        gl.uniform1f(uniforms.u_night, this.night);
        gl.uniform1f(uniforms.u_blinds, this.blinds);
        gl.uniform1f(uniforms.u_reach, Math.max(560, Math.min(900, this.width * 0.52)));
      }

      gl.useProgram(programs.desk.program);
      gl.bindVertexArray(this.empty);
      gl.depthMask(false);
      gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
      gl.depthMask(true);

      const { program, uniforms } = programs.sheet;
      gl.useProgram(program);
      gl.uniform1i(uniforms.u_front, 0);
      gl.enable(gl.BLEND);
      gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA);
      for (const item of items) {
        if (item.fade <= 0) continue;
        gl.uniform3fv(uniforms.u_paper, item.paper);
        gl.uniform1f(uniforms.u_fade, item.fade);
        gl.uniform4f(uniforms.u_dissolve, item.dissolve, 0, 0, item.sheet.height / item.sheet.width);
        gl.bindTexture(gl.TEXTURE_2D, item.texture);
        gl.bindVertexArray(item.vao);
        gl.drawElements(gl.TRIANGLES, item.grid.length, gl.UNSIGNED_SHORT, 0);
      }
      gl.disable(gl.BLEND);
      gl.bindVertexArray(null);
    }

    /** Screen position of a point above the desk. */
    project(x, y, z) {
      const scale = CAMERA / (CAMERA - z);
      return [(x - this.width / 2) * scale + this.width / 2, (y - this.height / 2) * scale + this.height / 2];
    }

    /** Desk position under the pointer for something held at height z. */
    unproject(x, y, z) {
      const scale = (CAMERA - z) / CAMERA;
      return [(x - this.width / 2) * scale + this.width / 2, (y - this.height / 2) * scale + this.height / 2];
    }

    /** Finds the topmost sheet under a screen position, and the grid point nearest to it. */
    pick(x, y) {
      let best = null;
      for (const item of this.items) {
        const { position: p, columns, rows } = item.sheet;
        for (let r = 0; r < rows - 1; r++) {
          for (let c = 0; c < columns - 1; c++) {
            const i = r * columns + c;
            const quad = [i, i + 1, i + columns + 1, i + columns];
            const points = quad.map((k) => this.project(p[k * 3], p[k * 3 + 1], p[k * 3 + 2]));
            let inside = false;
            for (let m = 0, n = 3; m < 4; n = m++) {
              const [ax, ay] = points[m];
              const [bx, by] = points[n];
              if (ay > y !== by > y && x < ((bx - ax) * (y - ay)) / (by - ay) + ax) inside = !inside;
            }
            if (!inside) continue;
            let index = i;
            let nearest = Infinity;
            quad.forEach((k, m) => {
              const d = (points[m][0] - x) ** 2 + (points[m][1] - y) ** 2;
              if (d < nearest) [nearest, index] = [d, k];
            });
            const z = p[index * 3 + 2];
            if (!best || z > best.z) best = { item, index, z };
          }
        }
      }
      return best;
    }
  }

  return Stage;
})();
