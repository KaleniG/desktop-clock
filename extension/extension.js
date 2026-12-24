// A large clock with the date, on the desktop behind the windows.

import Clutter from 'gi://Clutter';
import Gio from 'gi://Gio';
import GLib from 'gi://GLib';
import GnomeDesktop from 'gi://GnomeDesktop';
import GObject from 'gi://GObject';
import St from 'gi://St';

import {MonitorConstraint} from 'resource:///org/gnome/shell/ui/layout.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';

const Clock = GObject.registerClass(
class Clock extends St.BoxLayout {
    _init() {
        super._init({
            name: 'desktop-clock', // Desktop Music looks for it, to sit below it
            style_class: 'desktop-clock',
            orientation: Clutter.Orientation.VERTICAL,
            x_align: Clutter.ActorAlign.CENTER,
            x_expand: true,
            y_expand: true,
            y_align: Clutter.ActorAlign.START,
        });
        this._time = new St.Label({
            style_class: 'desktop-clock-time',
            x_align: Clutter.ActorAlign.CENTER,
        });
        this._date = new St.Label({
            style_class: 'desktop-clock-date',
            x_align: Clutter.ActorAlign.CENTER,
        });
        this.add_child(this._time);
        this.add_child(this._date);

        // GNOME's own clock: follows the 12/24-hour setting, the time zone and
        // waking up from sleep.
        this._settings = new Gio.Settings({schema_id: 'org.gnome.desktop.interface'});
        this._wallClock = new GnomeDesktop.WallClock();
        this._wallClock.connectObject('notify::clock', () => this._update(), this);
        this._settings.connectObject('changed::clock-format', () => this._update(), this);
        this._update();
    }

    _update() {
        const now = GLib.DateTime.new_now_local();
        const hours24 = this._settings.get_string('clock-format') === '24h';
        this._time.text = now.format(hours24 ? '%H:%M' : '%-I:%M');
        const date = now.format('%A %-d %B');
        this._date.text = date.charAt(0).toUpperCase() + date.slice(1);
    }
});

export default class DesktopClockExtension extends Extension {
    enable() {
        const [, json] = this.dir.get_child('config.json').load_contents(null);
        const {position} = JSON.parse(new TextDecoder().decode(json));

        // Behind the windows, on top of the wallpaper.
        const background = Main.layoutManager._backgroundGroup;
        this._desktop = new St.Widget({layout_manager: new Clutter.BinLayout()});
        this._desktop.add_constraint(new MonitorConstraint({primary: true}));
        const clock = new Clock();
        this._desktop.add_child(clock);

        // Larger screens get a larger clock, though not fully in proportion.
        const fit = () => {
            const height = Main.layoutManager.primaryMonitor?.height;
            if (!height)
                return;
            const {scaleFactor} = St.ThemeContext.get_for_stage(global.stage);
            clock.style = `font-size: ${(10 * Math.sqrt(height / scaleFactor / 1080)).toFixed(1)}px;`;
            clock.translation_y = Math.round(height * position);
        };
        fit();
        Main.layoutManager.connectObject('monitors-changed', fit, this);

        background.add_child(this._desktop);
        // A new wallpaper or screen adds its picture on top.
        background.connectObject('child-added', (_group, child) => {
            if (child !== this._desktop)
                background.set_child_above_sibling(this._desktop, null);
        }, this);
    }

    disable() {
        Main.layoutManager.disconnectObject(this);
        Main.layoutManager._backgroundGroup.disconnectObject(this);
        this._desktop.destroy();
        this._desktop = null;
    }
}
