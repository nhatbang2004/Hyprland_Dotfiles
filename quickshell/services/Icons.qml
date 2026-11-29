pragma Singleton

import QtQuick
import Quickshell

// Material icon names -> JetBrainsMono Nerd Font glyphs.
// The shell uses Nerd Font everywhere, so the widgets ported from
// quickshell-dots keep their Material names and get translated here.
Singleton {
    id: root

    readonly property var glyphs: ({
        // Network
        "wifi": "\u{f05a9}",
        "wifi_off": "\u{f05aa}",
        "lock": "\u{f033e}",
        "link_off": "\u{f0338}",
        "check": "\u{f012c}",
        "visibility": "\u{f0208}",
        "visibility_off": "\u{f0209}",
        "progress_activity": "\u{f0772}",
        "arrow_forward": "\u{f0054}",
        "arrow_back": "\u{f004d}",

        // Bluetooth
        "bluetooth": "\u{f00af}",
        "bluetooth_disabled": "\u{f00b2}",
        "bluetooth_connected": "\u{f00b1}",
        "headphones": "\u{f02cb}",
        "speaker": "\u{f04c3}",
        "smartphone": "\u{f011c}",
        "mouse": "\u{f037d}",
        "keyboard": "\u{f030c}",
        "sports_esports": "\u{f0297}",
        "computer": "\u{f0379}",
        "delete": "\u{f01b4}",

        // Power / battery
        "energy_savings_leaf": "\u{f032a}",
        "balance": "\u{f05d1}",
        "speed": "\u{f04c5}",
        "bedtime": "\u{f0594}",
        "logout": "\u{f0343}",
        "restart_alt": "\u{f0709}",
        "power_settings_new": "\u{f0425}",
        "power": "\u{f0425}",
        "battery_full": "\u{f0079}",
        "battery_charging_full": "\u{f0084}",
        "battery_0_bar": "\u{f008e}",
        "battery_1_bar": "\u{f007b}",
        "battery_2_bar": "\u{f007c}",
        "battery_3_bar": "\u{f007e}",
        "battery_4_bar": "\u{f007f}",
        "battery_5_bar": "\u{f0081}",
        "battery_6_bar": "\u{f0082}",
        "battery_charging_10": "\u{f089c}",
        "battery_charging_20": "\u{f0086}",
        "battery_charging_30": "\u{f0087}",
        "battery_charging_40": "\u{f0088}",
        "battery_charging_50": "\u{f089d}",
        "battery_charging_60": "\u{f0089}",
        "battery_charging_70": "\u{f089e}",
        "battery_charging_80": "\u{f008a}",
        "battery_charging_90": "\u{f008b}",
        "battery_charging_100": "\u{f0085}",

        // Volume
        "volume_off": "\u{f0581}",
        "no_sound": "\u{f0581}",
        "volume_mute": "\u{f075f}",
        "volume_low": "\u{f057f}",
        "volume_down": "\u{f0580}",
        "volume_medium": "\u{f0580}",
        "volume_high": "\u{f057e}",
        "volume_up": "\u{f057e}",

        // Weather (open-meteo codes)
        "clear_night": "\u{f0594}",
        "sunny": "\u{f0599}",
        "partly_cloudy_night": "\u{f0f31}",
        "partly_cloudy_day": "\u{f0595}",
        "cloud": "\u{f015f}",
        "cloud_off": "\u{f0164}",
        "foggy": "\u{f0591}",
        "rainy_light": "\u{f0597}",
        "rainy": "\u{f0597}",
        "rainy_heavy": "\u{f0596}",
        "weather_snowy": "\u{f0598}",
        "snowing_heavy": "\u{f0f36}",
        "thunderstorm": "\u{f0593}",

        // Time / calendar
        "calendar_month": "\u{f0e17}",
        "clock": "\u{f0954}",
        "chevron_left": "\u{f0141}",
        "chevron_right": "\u{f0142}",
        "chevron_down": "\u{f0140}",
        "unfold_more": "\u{f0761}",

        // Notifications


        // Misc
    
        "location_on": "\u{f034e}",
        "play_arrow": "\u{f040a}",
        "pause": "\u{f03e4}",
        "skip_next": "\u{f04ad}",
        "skip_previous": "\u{f04ae}",
        "shuffle": "\u{f049d}",
        "repeat": "\u{f0456}",
        "music_note": "\u{f0387}",
        "music_off": "\u{f075b}",
        "favorite": "\u{f02d1}",
        "search": "\u{f0349}",
        "tune": "\u{f062e}",
        "edit_note": "\u{f1781}",
        "timer_off": "\u{f13ac}",
        "content_paste": "\u{f0192}",
        "sync": "\u{f04e6}",
        "undo": "\u{f054c}",
        "queue_music": "\u{f0cb8}",
        "rss_feed": "\u{f046b}",
        "hearing": "\u{f07c5}",
        "keyboard_capslock": "\u{f030e}",
        "replay_5": "\u{f0459}"
    })

    function glyph(name) {
        if (!name)
            return "";
        return glyphs[name] ?? name;
    }
}
