(function () {
  if (typeof ObjC === "undefined") return;

  var DateView = ObjC.classes.CSFLockScreenDateView || ObjC.classes.SBFLockScreenDateView;
  var UIFont = ObjC.classes.UIFont;
  var UIColor = ObjC.classes.UIColor;
  if (!DateView || !UIFont || !UIColor) return;

  var origLayout = DateView["- layoutSubviews"];
  if (!origLayout) return;

  DateView["- layoutSubviews"] = function () {
    origLayout.call(this);

    try {
      var timeLabel = this.valueForKey_("_timeLabel");
      if (timeLabel) {
        timeLabel.setNumberOfLines_(2);
        timeLabel.setTextAlignment_(0);
        timeLabel.setLineBreakMode_(0);

        var currentFont = timeLabel.font();
        var size = currentFont ? currentFont.pointSize() : 86;
        timeLabel.setFont_(UIFont.monospacedDigitSystemFontOfSize_weight_(size, -0.3));

        var text = String(timeLabel.text() || "");
        if (text.indexOf(":") !== -1) {
          var parts = text.split(":");
          var hh = parts[0].length === 1 ? "0" + parts[0] : parts[0];
          var mm = parts[1].length === 1 ? "0" + parts[1] : parts[1];
          timeLabel.setText_(hh + "\n" + mm);
        }

        var layer = timeLabel.layer();
        if (layer) {
          layer.setShadowColor_(UIColor.blackColor().CGColor());
          layer.setShadowOpacity_(0.55);
          layer.setShadowRadius_(12.0);
          layer.setShadowOffset_({ width: 0, height: 6 });
        }

        var frame = timeLabel.frame();
        frame.origin.x = 28;
        frame.size.width = 160;
        frame.size.height = size * 2.15;
        timeLabel.setFrame_(frame);
      }

      var dateView = this.valueForKey_("_dateSubtitleView");
      if (dateView) {
        var dFrame = dateView.frame();
        dFrame.origin.x = 30;
        dateView.setFrame_(dFrame);
      }
    } catch (e) {}
  };
})();
