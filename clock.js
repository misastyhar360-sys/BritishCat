(function () {
  if (typeof ObjC === "undefined") return;

  var UIFont = ObjC.classes.UIFont;
  var UIColor = ObjC.classes.UIColor;
  var UILabel = ObjC.classes.UILabel;
  if (!UIFont || !UIColor || !UILabel) return;

  var targetNames = [
    "CSProminentTimeView",
    "PRPosterTimeView",
    "CSProminentDisplayView",
    "CSFLockScreenDateView",
    "SBFLockScreenDateView"
  ];

  function patchLabelsInView(rootView) {
    if (!rootView) return;
    var subviews = rootView.subviews();
    if (!subviews) return;
    var count = subviews.count();

    for (var i = 0; i < count; i++) {
      var sub = subviews.objectAtIndex_(i);
      if (sub.isKindOfClass_(UILabel)) {
        var txt = String(sub.text() || "");
        if (txt.indexOf(":") !== -1 && txt.length <= 8) {
          sub.setNumberOfLines_(2);
          sub.setTextAlignment_(0);
          sub.setLineBreakMode_(0);

          var fnt = sub.font();
          var sz = fnt ? fnt.pointSize() : 88;
          sub.setFont_(UIFont.monospacedDigitSystemFontOfSize_weight_(sz, -0.3));

          var parts = txt.split(":");
          var hh = parts[0].trim();
          var mm = parts[1].trim();
          if (hh.length === 1) hh = "0" + hh;
          if (mm.length === 1) mm = "0" + mm;
          sub.setText_(hh + "\n" + mm);

          var layer = sub.layer();
          if (layer) {
            layer.setShadowColor_(UIColor.blackColor().CGColor());
            layer.setShadowOpacity_(0.6);
            layer.setShadowRadius_(14.0);
            layer.setShadowOffset_({ width: 0, height: 6 });
          }

          var fr = sub.frame();
          fr.origin.x = 28;
          fr.size.width = 180;
          fr.size.height = sz * 2.2;
          sub.setFrame_(fr);
        }
      }
      patchLabelsInView(sub);
    }
  }

  for (var c = 0; c < targetNames.length; c++) {
    var Cls = ObjC.classes[targetNames[c]];
    if (!Cls || !Cls["- layoutSubviews"]) continue;

    (function (TargetClass) {
      var orig = TargetClass["- layoutSubviews"];
      TargetClass["- layoutSubviews"] = function () {
        orig.call(this);
        try {
          patchLabelsInView(this);
        } catch (e) {}
      };
    })(Cls);
  }
})();

