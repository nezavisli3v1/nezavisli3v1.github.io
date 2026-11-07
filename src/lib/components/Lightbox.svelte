<script>
  // Prohlížení fotek přes celou obrazovku. items: [{ src, caption }], index: číslo otevřené fotky nebo null.
  let { items, index = $bindable(null) } = $props();
  const cur = $derived(index === null ? null : items[index]);
  const step = (dir) => (index = (index + dir + items.length) % items.length);
  function key(e) {
    if (index === null) return;
    if (e.key === 'Escape') index = null;
    else if (e.key === 'ArrowRight') step(1);
    else if (e.key === 'ArrowLeft') step(-1);
  }
  // přejetí prstem doleva/doprava
  let x0 = null;
  const ts = (e) => (x0 = e.touches[0].clientX);
  const te = (e) => { if (x0 === null) return; const dx = e.changedTouches[0].clientX - x0; x0 = null; if (Math.abs(dx) > 50 && items.length > 1) step(dx < 0 ? 1 : -1); };
</script>

<svelte:window onkeydown={key} />

{#if cur}
  <div class="lb" role="dialog" aria-modal="true" aria-label={cur.caption || 'Fotka'} ontouchstart={ts} ontouchend={te}>
    <button class="lbbg" aria-label="Zavřít" onclick={() => (index = null)}></button>
    <figure>
      <img src={cur.src} alt={cur.caption || ''}>
      <figcaption>
        <span>{cur.caption}{#if items.length > 1}{`${cur.caption ? ' · ' : ''}${index + 1} / ${items.length}`}{/if}</span>
        <a href={cur.src} target="_blank" rel="noopener">Otevřít v plné velikosti</a>
      </figcaption>
    </figure>
    {#if items.length > 1}
      <button class="nav prev" onclick={() => step(-1)} aria-label="Předchozí">‹</button>
      <button class="nav next" onclick={() => step(1)} aria-label="Další">›</button>
    {/if}
    <button class="close" onclick={() => (index = null)} aria-label="Zavřít">✕</button>
  </div>
{/if}

<style>
  .lb { position: fixed; inset: 0; z-index: 30; background: #0B0F1A; display: grid; place-items: center; padding: calc(16px + env(safe-area-inset-top, 0px)) max(16px, env(safe-area-inset-right, 0px)) calc(16px + env(safe-area-inset-bottom, 0px)) max(16px, env(safe-area-inset-left, 0px)); }
  .lbbg { position: absolute; inset: 0; background: transparent; border: 0; padding: 0; cursor: zoom-out; }
  figure { position: relative; margin: 0; max-width: 100%; max-height: 100%; display: flex; flex-direction: column; gap: 8px; }
  figure img { max-width: 100%; max-height: calc(100vh - 110px); object-fit: contain; border-radius: 4px; }
  figcaption { display: flex; justify-content: space-between; gap: 12px; flex-wrap: wrap; color: #fff; font-size: 14px; }
  figcaption a { color: #9fd0ff; }
  .nav, .close { position: absolute; border: 0; background: rgba(255,255,255,.14); color: #fff; border-radius: 50%; width: 44px; height: 44px; font-size: 26px; line-height: 1; }
  .nav:hover, .close:hover { background: rgba(255,255,255,.26); }
  .prev { left: max(12px, env(safe-area-inset-left, 0px)); top: 50%; transform: translateY(-50%); }
  .next { right: max(12px, env(safe-area-inset-right, 0px)); top: 50%; transform: translateY(-50%); }
  .close { top: calc(12px + env(safe-area-inset-top, 0px)); right: max(12px, env(safe-area-inset-right, 0px)); font-size: 18px; }
</style>
