package mods.frostgaard_cage_helper;

import mods.api.Context;
import mods.api.settings.Flag;
import mods.api.settings.Slider;

class Config {
	public static inline final DEFAULT_X = 140;
	public static inline final DEFAULT_Y = 150;

	public var alwaysShow(get, never):Bool;
	public var showTileId(get, never):Bool;
	public var x(get, never):Int;
	public var y(get, never):Int;

	var alwaysShowFlag:Flag;
	var showTileIdFlag:Flag;
	var posXSlider:Slider;
	var posYSlider:Slider;

	public function new(context:Context, onDisplayChange:Void->Void, onPositionChange:Void->Void) {
		alwaysShowFlag = context.settings.flag(
			"always_show",
			"Always Show",
			"Show \"No cage exit\" on floors without a 3-cage exit.",
			false
		);
		showTileIdFlag = context.settings.flag(
			"show_tile_id",
			"Show Exit Tile ID",
			"Also display the floor's exit tile ID in the overlay.",
			false
		);
		posXSlider = context.settings.slider("pos_x", "Overlay X", "Horizontal position of the indicator.", 0, 1920, 5, DEFAULT_X, 0);
		posYSlider = context.settings.slider("pos_y", "Overlay Y", "Vertical position of the indicator.", 0, 1080, 5, DEFAULT_Y, 0);

		alwaysShowFlag.onChange(function(_) onDisplayChange());
		showTileIdFlag.onChange(function(_) onDisplayChange());
		posXSlider.onChange(function(_) onPositionChange());
		posYSlider.onChange(function(_) onPositionChange());
	}

	function get_alwaysShow():Bool {
		return alwaysShowFlag.value;
	}

	function get_showTileId():Bool {
		return showTileIdFlag.value;
	}

	function get_x():Int {
		return Math.round(posXSlider.value);
	}

	function get_y():Int {
		return Math.round(posYSlider.value);
	}
}
