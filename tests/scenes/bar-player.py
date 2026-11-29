#!/usr/bin/env python3
"""A stand-in media player for the bar scenes (runs in the test VM).

Owns org.mpris.MediaPlayer2.nc77scene on the session bus and reports one track
playing, so the bar's now-playing slot has something to show without audio.
python-gobject is in Omarchy's base package list. Usage: bar-player.py [title] [artist]
"""
import sys

from gi.repository import Gio, GLib

NAME = "org.mpris.MediaPlayer2.nc77scene"
PATH = "/org/mpris/MediaPlayer2"
XML = """
<node>
  <interface name="org.mpris.MediaPlayer2">
    <method name="Raise"/>
    <method name="Quit"/>
    <property name="CanQuit" type="b" access="read"/>
    <property name="CanRaise" type="b" access="read"/>
    <property name="HasTrackList" type="b" access="read"/>
    <property name="Identity" type="s" access="read"/>
    <property name="DesktopEntry" type="s" access="read"/>
    <property name="SupportedUriSchemes" type="as" access="read"/>
    <property name="SupportedMimeTypes" type="as" access="read"/>
  </interface>
  <interface name="org.mpris.MediaPlayer2.Player">
    <method name="Next"/>
    <method name="Previous"/>
    <method name="Pause"/>
    <method name="PlayPause"/>
    <method name="Stop"/>
    <method name="Play"/>
    <method name="Seek"><arg direction="in" type="x" name="Offset"/></method>
    <method name="SetPosition"><arg direction="in" type="o" name="TrackId"/><arg direction="in" type="x" name="Position"/></method>
    <method name="OpenUri"><arg direction="in" type="s" name="Uri"/></method>
    <signal name="Seeked"><arg type="x" name="Position"/></signal>
    <property name="PlaybackStatus" type="s" access="read"/>
    <property name="LoopStatus" type="s" access="read"/>
    <property name="Rate" type="d" access="read"/>
    <property name="Shuffle" type="b" access="read"/>
    <property name="Metadata" type="a{sv}" access="read"/>
    <property name="Volume" type="d" access="read"/>
    <property name="Position" type="x" access="read"/>
    <property name="MinimumRate" type="d" access="read"/>
    <property name="MaximumRate" type="d" access="read"/>
    <property name="CanGoNext" type="b" access="read"/>
    <property name="CanGoPrevious" type="b" access="read"/>
    <property name="CanPlay" type="b" access="read"/>
    <property name="CanPause" type="b" access="read"/>
    <property name="CanSeek" type="b" access="read"/>
    <property name="CanControl" type="b" access="read"/>
  </interface>
</node>
"""

title = sys.argv[1] if len(sys.argv) > 1 else "Rain on the Harbour Lights"
artist = sys.argv[2] if len(sys.argv) > 2 else "Signal Choir"
state = {"status": "Playing"}

PROPS = {
    "CanQuit": GLib.Variant("b", True),
    "CanRaise": GLib.Variant("b", False),
    "HasTrackList": GLib.Variant("b", False),
    "Identity": GLib.Variant("s", "Scene player"),
    "DesktopEntry": GLib.Variant("s", "nc77-scene-player"),
    "SupportedUriSchemes": GLib.Variant("as", []),
    "SupportedMimeTypes": GLib.Variant("as", []),
    "LoopStatus": GLib.Variant("s", "None"),
    "Rate": GLib.Variant("d", 1.0),
    "Shuffle": GLib.Variant("b", False),
    "Metadata": GLib.Variant("a{sv}", {
        "mpris:trackid": GLib.Variant("o", "/org/nc77/scene/track/1"),
        "mpris:length": GLib.Variant("x", 245000000),
        "xesam:title": GLib.Variant("s", title),
        "xesam:artist": GLib.Variant("as", [artist]),
    }),
    "Volume": GLib.Variant("d", 1.0),
    "Position": GLib.Variant("x", 61000000),
    "MinimumRate": GLib.Variant("d", 1.0),
    "MaximumRate": GLib.Variant("d", 1.0),
    "CanGoNext": GLib.Variant("b", True),
    "CanGoPrevious": GLib.Variant("b", True),
    "CanPlay": GLib.Variant("b", True),
    "CanPause": GLib.Variant("b", True),
    "CanSeek": GLib.Variant("b", False),
    "CanControl": GLib.Variant("b", True),
}

loop = GLib.MainLoop()
node = Gio.DBusNodeInfo.new_for_xml(XML)


def changed(conn):
    conn.emit_signal(None, PATH, "org.freedesktop.DBus.Properties", "PropertiesChanged",
                     GLib.Variant("(sa{sv}as)", ("org.mpris.MediaPlayer2.Player",
                                                 {"PlaybackStatus": GLib.Variant("s", state["status"])}, [])))


def on_call(conn, sender, path, iface, method, params, invocation):
    if method == "Quit":
        loop.quit()
    elif method in ("PlayPause", "Play", "Pause", "Stop"):
        playing = state["status"] == "Playing"
        state["status"] = {"PlayPause": "Paused" if playing else "Playing", "Play": "Playing",
                           "Pause": "Paused", "Stop": "Stopped"}[method]
        changed(conn)
    invocation.return_value(None)


def on_get(conn, sender, path, iface, prop):
    if prop == "PlaybackStatus":
        return GLib.Variant("s", state["status"])
    return PROPS.get(prop)


def on_bus(conn, name):
    for iface in node.interfaces:
        conn.register_object(PATH, iface, on_call, on_get, None)


Gio.bus_own_name(Gio.BusType.SESSION, NAME, Gio.BusNameOwnerFlags.NONE, on_bus, None, lambda *_: loop.quit())
loop.run()
