import 'dart:js_interop';
import 'package:web/web.dart' as web;

String? getWebStorageItem(String key) {
  try {
    return web.window.localStorage.getItem(key);
  } catch (_) {
    return null;
  }
}

void setWebStorageItem(String key, String value) {
  try {
    web.window.localStorage.setItem(key, value);
  } catch (_) {}
}

void syncWebTheme(String mode) {
  try {
    final doc = web.document;
    final bool useLight;
    if (mode == 'light') {
      useLight = true;
    } else if (mode == 'dark') {
      useLight = false;
    } else {
      useLight = web.window.matchMedia('(prefers-color-scheme: light)').matches;
    }
    final bg = useLight ? '#F9FAFB' : '#020420';
    final root = doc.documentElement;
    if (root != null) {
      if (useLight) {
        root.classList.add('light-theme');
      } else {
        root.classList.remove('light-theme');
      }
      root.setAttribute('style', 'color-scheme: ${useLight ? 'light' : 'dark'};');
    }
    final body = doc.body;
    if (body != null) {
      if (useLight) {
        body.classList.add('light-theme');
      } else {
        body.classList.remove('light-theme');
      }
      body.style.backgroundColor = bg;
    }
    final metas = doc.querySelectorAll('meta[name="theme-color"]');
    if (mode == 'light' || mode == 'dark') {
      for (var i = 0; i < metas.length; i++) {
        final node = metas.item(i);
        if (node != null && node.isA<web.Element>()) {
          (node as web.Element).setAttribute('content', bg);
        }
      }
    } else if (metas.length >= 2) {
      final first = metas.item(0);
      final second = metas.item(1);
      if (first != null && first.isA<web.Element>()) {
        (first as web.Element).setAttribute('content', '#F9FAFB');
      }
      if (second != null && second.isA<web.Element>()) {
        (second as web.Element).setAttribute('content', '#020420');
      }
    }
  } catch (_) {}
}
