package mods.frostgaard_cage_helper;

import mods.api.dungeon.Floor;

class CageExits {
	static final TILES:Map<String, String> = [
		"669.1363371508397" => "LEFT",
		"41.1363369211000" => "MIDDLE",
		"619.1363371486601" => "RIGHT"
	];

	public var cage(default, null):Null<String>;
	public var matchedTileId(default, null):Null<String>;
	public var exitTileIds(default, null):Array<String> = [];
	public var categoriesLoaded(default, null):Bool = false;

	public function new() {}

	public function scan(floor:Floor):Void {
		var tiles = floor.tiles;
		if (tiles.length == 0)
			return;

		var hasCategory = false;
		var foundExits:Array<String> = [];

		for (tile in tiles) {
			if (tile.category != "")
				hasCategory = true;

			if (tile.category == "EXIT_TILE" && tile.id != "")
				foundExits.push(tile.id);

			if (cage == null) {
				var match = TILES.get(tile.id);
				if (match != null) {
					cage = match;
					matchedTileId = tile.id;
				}
			}
		}

		if (hasCategory)
			categoriesLoaded = true;
		if (foundExits.length > 0)
			exitTileIds = foundExits;
	}

	public function needsMoreInfo(wantExitId:Bool):Bool {
		if (cage == null && exitTileIds.length == 0 && !categoriesLoaded)
			return true;
		if (wantExitId && matchedTileId == null && !categoriesLoaded)
			return true;
		return false;
	}

	public function formatExitIds():String {
		if (exitTileIds.length > 0)
			return exitTileIds.join(", ");
		if (matchedTileId != null)
			return matchedTileId;
		return "...";
	}
}
