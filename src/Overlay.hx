package mods.frostgaard_cage_helper;

import openfl.display.Shape;
import openfl.display.Sprite;
import openfl.text.TextField;
import openfl.text.TextFormat;

class Overlay {
	static inline final PAD_X = 12;
	static inline final PAD_Y = 6;

	var parent:Sprite;
	var panel:Sprite;
	var bg:Shape;
	var label:TextField;
	var detectedFormat:TextFormat;
	var neutralFormat:TextFormat;

	public function new(parent:Sprite) {
		this.parent = parent;

		panel = new Sprite();
		panel.mouseEnabled = false;
		panel.mouseChildren = false;
		panel.visible = false;

		bg = new Shape();
		detectedFormat = new TextFormat("_sans", 20, 0xFFF2CC, true);
		neutralFormat = new TextFormat("_sans", 20, 0xCCCCCC, true);

		label = new TextField();
		label.selectable = false;
		label.mouseEnabled = false;
		label.multiline = true;
		label.wordWrap = false;
		label.defaultTextFormat = detectedFormat;
		label.x = PAD_X;
		label.y = PAD_Y;

		panel.addChild(bg);
		panel.addChild(label);
		parent.addChild(panel);
	}

	public function show(text:String, highlighted:Bool):Void {
		label.defaultTextFormat = highlighted ? detectedFormat : neutralFormat;
		label.text = text;
		label.width = label.textWidth + 12;
		label.height = label.textHeight + 8;

		var boxW = label.width + PAD_X * 2;
		var boxH = label.height + PAD_Y * 2;

		bg.graphics.clear();
		bg.graphics.lineStyle(2, highlighted ? 0xD8B46A : 0x6E6A78, 0.9);
		bg.graphics.beginFill(0x18141A, 0.82);
		bg.graphics.drawRoundRect(0, 0, boxW, boxH, 8, 8);
		bg.graphics.endFill();

		panel.visible = true;
	}

	public function hide():Void {
		panel.visible = false;
	}

	public function setPosition(x:Int, y:Int):Void {
		panel.x = x;
		panel.y = y;
	}

	public function dispose():Void {
		if (panel.parent == parent)
			parent.removeChild(panel);
	}
}
