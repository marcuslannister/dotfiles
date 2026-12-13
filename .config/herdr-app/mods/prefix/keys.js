// The TUI keymap from ~/.config/herdr/config.toml, after the prefix key:
// the person's own bindings plus the TUI defaults they did not override.
// Pure (no imports), so test.mjs can run it with node.

const pane = (direction) => ["pane.go", { direction }];
const swap = (direction) => ["pane.swap", { direction }];
const size = (direction) => ["pane.resize", { direction }];

// key: [hint, command, args]
export const PREFIX = {
  u: ["pane up", ...pane("up")],
  h: ["pane left", ...pane("left")],
  j: ["pane down", ...pane("down")],
  l: ["pane right", ...pane("right")],
  H: ["swap left", ...swap("left")],
  J: ["swap down", ...swap("down")],
  K: ["swap up", ...swap("up")],
  L: ["swap right", ...swap("right")],
  v: ["split right", "pane.split", { direction: "right" }],
  "-": ["split down", "pane.split", { direction: "down" }],
  x: ["close pane", "pane.close"],
  z: ["zoom pane", "pane.zoom"],
  c: ["new tab", "tab.new"],
  T: ["rename tab", "tab.rename"],
  X: ["close tab", "tab.close"],
  N: ["new space", "space.new"],
  W: ["rename space", "space.rename"],
  D: ["close space", "space.close"],
  k: ["go to…", "mod.open", { name: "picker" }],
  g: ["go to…", "mod.open", { name: "picker" }],
  b: ["sidebar", "layout.toggle", { id: "sidebar" }],
  s: ["settings", "app.settings"],
  "?": ["keys", "app.help"],
  q: ["close window", "window.close"],
};
for (let n = 1; n <= 9; n++) PREFIX[n] = [`tab ${n}`, "tab.select", { index: n }];

// Modes that stay open until Esc or Enter.
export const MODES = {
  nav: {
    j: ["next space", "space.next"],
    k: ["previous space", "space.prev"],
    up: ["pane up", ...pane("up")],
    down: ["pane down", ...pane("down")],
    h: ["pane left", ...pane("left")],
    l: ["pane right", ...pane("right")],
    left: ["pane left", ...pane("left")],
    right: ["pane right", ...pane("right")],
  },
  resize: {
    h: ["left", ...size("left")],
    j: ["down", ...size("down")],
    k: ["up", ...size("up")],
    l: ["right", ...size("right")],
    left: ["left", ...size("left")],
    down: ["down", ...size("down")],
    up: ["up", ...size("up")],
    right: ["right", ...size("right")],
  },
};
const ENTER = { w: "nav", r: "resize" };

export function keyName({ key, modifiers: m }) {
  if (m.shift && /^[a-z]$/.test(key)) return key.toUpperCase();
  if (m.shift && key === "/") return "?";
  return key;
}

// mode is null right after the prefix. Returns one of
// {send}, {close}, {mode}, {command, args, stay} or null (ignore the key).
export function resolve(mode, e) {
  const { control, alt, platform } = e.modifiers;
  if (!mode && control && e.key === "e") return { send: "ctrl-e" };
  const name = keyName(e);
  const table = mode ? MODES[mode] : PREFIX;
  const hit = !control && !alt && !platform && Object.hasOwn(table, name) ? table[name] : null;
  if (hit) return { command: hit[1], args: hit[2] ?? {}, stay: Boolean(mode) };
  if (!mode && Object.hasOwn(ENTER, name)) return { mode: ENTER[name] };
  if (!mode || name === "escape" || name === "enter") return { close: true };
  return null;
}
