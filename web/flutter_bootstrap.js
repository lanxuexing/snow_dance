{{flutter_js}}
{{flutter_build_config}}

(function () {
  const params = new URLSearchParams(window.location.search);
  const rendererParam = params.get('renderer');

  const config = {
    canvasKitBaseUrl: "canvaskit/",
    // Flutter 3.50+ 全面解锁 Chrome/Edge (Blink 137+)、Safari (WebKit 26.2+) 与 Firefox (Gecko 147+) 的 Wasm 直通
    wasmAllowList: {
      blink: true,
      webkit: true,
      gecko: true,
    },
    // 在 CanvasKit 回退路径上优先使用浏览器原生 TextCluster 排版（Flutter 3.50+）
    preferWebParagraph: true,
    // 静态托管平台（如 GitHub Pages）未开启 COOP/COEP 时静默单线程提示
    suppressMultithreadingWarning: true,
  };

  if (rendererParam === 'wimp') {
    config.enableWimp = true;
  } else if (rendererParam === 'webparagraph') {
    // 强制走 CanvasKit + WebParagraph 路径，便于直接对比测试浏览器原生排版
    config.renderer = 'canvaskit';
    config.preferWebParagraph = true;
  } else if (rendererParam === 'canvaskit' || rendererParam === 'skwasm') {
    config.renderer = rendererParam;
  }

  let loadersDismissed = false;
  function dismissLoaders() {
    if (loadersDismissed) return;
    loadersDismissed = true;

    const fadeAndRemove = (el) => {
      if (!el) return;
      el.style.transition = 'opacity 0.25s ease-out';
      el.style.opacity = '0';
      setTimeout(() => {
        if (el.parentNode) el.parentNode.removeChild(el);
      }, 250);
    };

    fadeAndRemove(document.getElementById('loading'));
    fadeAndRemove(document.getElementById('top-loader'));
  }

  // 在 Flutter 渲染出首帧的瞬间无缝撤去骨架屏，避免空窗闪烁
  window.addEventListener('flutter-first-frame', dismissLoaders, { once: true });

  _flutter.loader.load({
    config,
    onEntrypointLoaded: async function (engineInitializer) {
      const appRunner = await engineInitializer.initializeEngine();
      await appRunner.runApp();
      // 兜底：若某些环境下首帧事件已提前触发或延迟，确保加载器最终移除
      setTimeout(dismissLoaders, 300);
    },
  });
})();
