"""Pack the unthreaded Godot 4.8 web export as a single offline page."""
import base64
import gzip
import json
import sys
from pathlib import Path

folder, out = map(Path, sys.argv[1:3])
html = (folder / "index.html").read_text()
js = (folder / "index.js").read_text()
packed = {}
for ext in ("wasm", "pck"):
    name = "index." + ext
    data = (folder / name).read_bytes()
    packed[name] = base64.b64encode(gzip.compress(data, compresslevel=6, mtime=0)).decode()
for ext in ("audio.worklet.js", "audio.position.worklet.js"):
    text = (folder / ("index." + ext)).read_text()
    old = "return `${loadPath}." + ext + "`;"
    assert old in js
    js = js.replace(old, "return 'data:text/javascript;base64," + base64.b64encode(text.encode()).decode() + "';")
js = js.replace("navigator.serviceWorker.getRegistration()", "Promise.resolve(undefined)")
setup = """
const bundle = %s;
const originalFetch = window.fetch.bind(window);
window.fetch = function (request, options) {
  const name = String(request.url || request).split('/').pop();
  if (!Object.hasOwn(bundle, name)) return originalFetch(request, options);
  const bytes = Uint8Array.from(atob(bundle[name]), c => c.charCodeAt(0));
  const body = new Blob([bytes]).stream().pipeThrough(new DecompressionStream('gzip'));
  return Promise.resolve(new Response(body, {headers: {
    'Content-Type': name.endsWith('wasm') ? 'application/wasm' : 'application/octet-stream'
  }}));
};
window.addEventListener('contextmenu', e => e.preventDefault());
""" % json.dumps(packed)
html = html.replace('src="index.png"', 'src="data:image/png;base64,' + base64.b64encode((folder/"index.png").read_bytes()).decode()+'"')
html = html.replace('<script src="index.js"></script>', '<script>'+setup+js.replace('</script', '<\\/script')+'</script>')
import html as html_lib
notice = (Path(__file__).resolve().parents[1] / "NOTICE.txt").read_text()
html = html.replace("</body>", "<pre hidden id=credits>" + html_lib.escape(notice) + "</pre></body>")
out.write_text(html)
print(out, out.stat().st_size)
