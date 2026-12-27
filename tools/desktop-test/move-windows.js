// move and resize every normal window many times
var t = new QTimer(); var n = 0;
t.interval = 40;
t.timeout.connect(function () {
  n++;
  workspace.windowList().forEach(function (w, i) {
    if (!w.normalWindow) return;
    var a = n / 8 + i;
    w.frameGeometry = {x: 500 + 400 * Math.cos(a), y: 200 + 180 * Math.sin(a), width: 800 + (n % 20) * 6, height: 500};
  });
  if (n % 25 == 0) { var l = workspace.windowList().filter(function (w) { return w.normalWindow; }); if (l.length) workspace.activeWindow = l[(n / 25) % l.length]; }
  if (n > 300) t.stop();
});
t.start();
