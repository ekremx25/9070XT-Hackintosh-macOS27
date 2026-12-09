ObjC.import('CoreGraphics');
ObjC.import('AppKit');
function run(argv) {
  var pidOf = function () {
    var apps = $.NSWorkspace.sharedWorkspace.runningApplications, out = [];
    return out;
  };
  var seen = {}, lines = [], end = Date.now() + 90000;
  while (Date.now() < end) {
    var arr = ObjC.castRefToObject($.CGWindowListCopyWindowInfo(1, 0));
    var n = arr.count;
    var m = $.NSEvent.mouseLocation;
    for (var i = 0; i < n; i++) {
      var w = arr.objectAtIndex(i);
      var path = '';
      var pid = w.objectForKey('kCGWindowOwnerPID').js;
      var app = $.NSRunningApplication.runningApplicationWithProcessIdentifier(pid);
      if (!app.isNil()) path = app.bundleURL.isNil() ? '' : app.bundleURL.path.js; else path = '';
      var exe = app.isNil() || app.executableURL.isNil() ? '' : app.executableURL.path.js;
      if (exe.indexOf('DockHelper') < 0) continue;
      var b = w.objectForKey('kCGWindowBounds');
      var num = w.objectForKey('kCGWindowNumber').js;
      var key = num + ':' + b.objectForKey('X').js + ',' + b.objectForKey('Y').js;
      if (seen[key]) continue;
      seen[key] = 1;
      lines.push(new Date().toISOString().substr(11, 12) + ' win=' + num +
        ' layer=' + w.objectForKey('kCGWindowLayer').js +
        ' x=' + b.objectForKey('X').js + ' y=' + b.objectForKey('Y').js +
        ' w=' + b.objectForKey('Width').js + ' h=' + b.objectForKey('Height').js +
        ' | mouse(cocoa) x=' + Math.round(m.x) + ' y=' + Math.round(m.y));
    }
    delay(0.15);
  }
  return lines.join('\n') || 'no DockHelper windows seen';
}
