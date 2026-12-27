package mods.frostgaard_cage_helper;

import mods.api.Context;
import mods.api.Mod;
import mods.api.dungeon.Floor;
import mods.api.dungeon.Hero;
import openfl.events.Event;

class Main extends Mod {
	static inline final REFRESH_INTERVAL = 15;
	static inline final MAX_REFRESH_TRIES = 20;

	var context:Null<Context>;
	var config:Null<Config>;
	var overlay:Null<Overlay>;

	var frameHandler:Null<Event->Void>;
	var listeningFrame:Bool = false;

	var currentFloor:Null<Floor>;
	var currentScan:Null<CageExits>;
	var refreshTries:Int = 0;
	var refreshCooldown:Int = 0;
	var loggedFloor:Bool = false;

	override public function init(context:Context):Void {
		this.context = context;
		config = new Config(context, onDisplaySettingChanged, syncPosition);

		context.onFloorEnter(onFloorEnter);
		context.onFloorExit(onFloorExit);
		context.onHeroSpawned(onHeroSpawned);
		context.log("loaded");
	}

	override public function ready(context:Context):Void {
		this.context = context;
		overlay = new Overlay(context.overlay);
		frameHandler = onFrame;
		syncPosition();
	}

	override public function dispose():Void {
		stopFrameLoop();
		if (overlay != null) {
			overlay.dispose();
			overlay = null;
		}
		currentFloor = null;
		currentScan = null;
	}

	function onFloorEnter(floor:Floor):Void {
		stopFrameLoop();
		currentFloor = floor;
		currentScan = new CageExits();
		refreshTries = 0;
		refreshCooldown = 0;
		loggedFloor = false;

		scanAndRender();
		if (needsRetry())
			startFrameLoop();
	}

	function onHeroSpawned(hero:Hero):Void {
		if (!hero.local || currentFloor == null || currentScan == null)
			return;
		if (!currentScan.categoriesLoaded || currentScan.exitTileIds.length == 0) {
			scanAndRender();
			if (!needsRetry())
				stopFrameLoop();
		}
	}

	function onFloorExit(_:Floor):Void {
		stopFrameLoop();
		currentFloor = null;
		currentScan = null;
		loggedFloor = false;
		if (overlay != null)
			overlay.hide();
	}

	function onDisplaySettingChanged():Void {
		if (currentFloor == null || currentScan == null)
			return;
		if (!currentScan.categoriesLoaded && config != null && config.showTileId) {
			refreshTries = 0;
			refreshCooldown = 0;
			scanAndRender();
			if (needsRetry())
				startFrameLoop();
			return;
		}
		render();
	}

	function syncPosition():Void {
		if (overlay == null || config == null)
			return;
		overlay.setPosition(config.x, config.y);
	}

	function needsRetry():Bool {
		if (currentFloor == null || currentScan == null)
			return false;
		var wantId = config != null && config.showTileId;
		return currentScan.needsMoreInfo(wantId);
	}

	function startFrameLoop():Void {
		if (listeningFrame || context == null || frameHandler == null)
			return;
		context.overlay.addEventListener(Event.ENTER_FRAME, frameHandler);
		listeningFrame = true;
	}

	function stopFrameLoop():Void {
		if (!listeningFrame || context == null || frameHandler == null)
			return;
		context.overlay.removeEventListener(Event.ENTER_FRAME, frameHandler);
		listeningFrame = false;
	}

	function onFrame(_:Event):Void {
		if (!needsRetry() || refreshTries >= MAX_REFRESH_TRIES) {
			stopFrameLoop();
			return;
		}

		if (refreshCooldown <= 0) {
			refreshCooldown = REFRESH_INTERVAL;
			refreshTries++;
			scanAndRender();
			if (!needsRetry())
				stopFrameLoop();
		} else {
			refreshCooldown--;
		}
	}

	function scanAndRender():Void {
		if (currentFloor == null || currentScan == null)
			return;

		currentScan.scan(currentFloor);
		if (!loggedFloor && currentScan.cage != null && context != null) {
			loggedFloor = true;
			context.log("3-cage exit detected: " + currentScan.cage + " (" + currentScan.matchedTileId + ")");
		}
		render();
	}

	function render():Void {
		if (overlay == null || config == null || currentFloor == null || currentScan == null) {
			if (overlay != null)
				overlay.hide();
			return;
		}

		var detected = currentScan.cage != null;
		if (!detected && !config.alwaysShow) {
			overlay.hide();
			return;
		}

		var text = detected ? ("Exit Cage: " + currentScan.cage) : "No cage exit";
		if (config.showTileId)
			text += "\nID: " + currentScan.formatExitIds();

		overlay.show(text, detected);
		syncPosition();
	}
}
