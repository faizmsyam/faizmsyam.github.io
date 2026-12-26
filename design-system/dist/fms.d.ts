/*! FMS Design System v2.1.0 | MIT License | (c) 2026 FMS Projects */
interface FmsRuntime {
  /** Starts every component inside root. Elements that already run are skipped. */
  mount(root?: ParentNode): void;
}

declare global {
  interface Window {
    FMS: FmsRuntime;
  }
  var FMS: FmsRuntime;
}

export {};
