// The TUI's prefix key: keys.json binds ctrl-e to mod.open:prefix, and the
// next key is looked up in keys.js. ctrl-e again types ctrl-e.

import { View, div } from "gpui-kit";
import { v_flex, h_flex } from "gpui-base";
import { run, props, closeOverlay, theme } from "herdr";
import { PREFIX, MODES, resolve } from "./keys.js";

const TITLE = { nav: "Spaces and panes · Esc to leave", resize: "Resize · Esc to leave" };

export default class Prefix extends View {
  init(_props, cx) {
    this.mode = null;
    this.handle = cx.focus_handle();
    this.handle.focus();
  }

  press(e, cx) {
    const hit = resolve(this.mode, e);
    cx.stop_propagation();
    if (!hit) return;
    if (hit.mode) {
      this.mode = hit.mode;
      cx.notify();
      return;
    }
    if (!hit.stay) closeOverlay(props().overlay);
    if (hit.send) run("terminal.send_key", { keys: hit.send });
    else if (hit.command) run(hit.command, hit.args);
    // Moving the pane focus can take the keyboard from this popup.
    if (hit.stay) cx.timer.after(30, () => this.handle.focus());
  }

  render() {
    const t = theme();
    const table = this.mode ? MODES[this.mode] : PREFIX;
    const rows = Object.entries(table).filter(([key]) => !/^[1-9]$/.test(key));
    if (!this.mode) rows.push(["1-9", ["tab N"]], ["w", ["spaces mode"]], ["r", ["resize mode"]]);
    return v_flex()
      .id("prefix")
      .track_focus(this.handle)
      .on_key_down((e, cx) => this.press(e, cx))
      .size_full()
      .min_h(0)
      .p(14)
      .gap(8)
      .bg(t.popover)
      .text_size(12)
      .child(div().font_semibold().text_color(t.foreground).child(TITLE[this.mode] ?? "Prefix"))
      .child(
        h_flex()
          .flex_wrap()
          .children(rows.map(([key, [hint]]) =>
            h_flex()
              .w(130)
              .h(20)
              .gap(8)
              .items_center()
              .child(div().w(28).flex_none().text_color(t.accent).child(key))
              .child(div().truncate().text_color(t.muted).child(hint)))),
      );
  }
}
