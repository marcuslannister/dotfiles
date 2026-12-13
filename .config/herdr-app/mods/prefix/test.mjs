// node test.mjs
import assert from "node:assert/strict";
import { resolve } from "./keys.js";

const press = (key, mods = {}) => ({ key, modifiers: { shift: false, control: false, alt: false, platform: false, ...mods } });

assert.deepEqual(resolve(null, press("u")), { command: "pane.go", args: { direction: "up" }, stay: false });
assert.deepEqual(resolve(null, press("3")), { command: "tab.select", args: { index: 3 }, stay: false });
assert.equal(resolve(null, press("x", { shift: true })).command, "tab.close");
assert.equal(resolve(null, press("x")).command, "pane.close");
assert.equal(resolve(null, press("/", { shift: true })).command, "app.help");
assert.deepEqual(resolve(null, press("e", { control: true })), { send: "ctrl-e" });
assert.deepEqual(resolve(null, press("x", { control: true })), { close: true });
assert.deepEqual(resolve(null, press("y")), { close: true });
assert.deepEqual(resolve(null, press("constructor")), { close: true });
assert.deepEqual(resolve(null, press("w")), { mode: "nav" });
assert.deepEqual(resolve("nav", press("k")), { command: "space.prev", args: {}, stay: true });
assert.deepEqual(resolve("resize", press("left")), { command: "pane.resize", args: { direction: "left" }, stay: true });
assert.deepEqual(resolve("nav", press("escape")), { close: true });
assert.equal(resolve("nav", press("y")), null);
console.log("ok");
