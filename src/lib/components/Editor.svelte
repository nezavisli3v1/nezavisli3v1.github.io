<script>
  import { onMount, onDestroy } from 'svelte';
  import { Editor } from '@tiptap/core';
  import StarterKit from '@tiptap/starter-kit';
  import { Placeholder } from '@tiptap/extensions';
  import { TableKit } from '@tiptap/extension-table';

  // Jednoduchý editor pro laiky: jen to, co článek opravdu potřebuje.
  let { html = $bindable(''), placeholder = 'Začněte psát…' } = $props();
  let el, editor = $state(null), tick = $state(0), linkOpen = $state(false), linkUrl = $state('');
  let tableOpen = $state(false), tRows = $state(3), tCols = $state(3), tHead = $state(true);

  onMount(() => {
    editor = new Editor({
      element: el,
      content: html,
      extensions: [
        StarterKit.configure({
          heading: { levels: [3] }, code: false, codeBlock: false, strike: false, horizontalRule: false,
          link: { openOnClick: false, autolink: true, defaultProtocol: 'https' }
        }),
        Placeholder.configure({ placeholder }),
        TableKit.configure({ table: { resizable: false } })
      ],
      editorProps: { attributes: { class: 'field prose', 'aria-label': 'Text článku', role: 'textbox', 'aria-multiline': 'true' } },
      onUpdate: ({ editor }) => { html = editor.isEmpty ? '' : editor.getHTML(); },
      onTransaction: () => tick++
    });
  });
  onDestroy(() => editor?.destroy());

  const is = (name, attrs) => (tick, editor?.isActive(name, attrs));
  const run = (fn) => fn(editor.chain().focus()).run();

  const clamp = (n, max) => Math.min(max, Math.max(1, Math.round(+n) || 1));
  function insertTable(e) {
    e.preventDefault();
    run((c) => c.insertTable({ rows: clamp(tRows, 30), cols: clamp(tCols, 8), withHeaderRow: tHead }));
    tableOpen = false;
  }

  function openLink() {
    if (editor.state.selection.empty && !is('link')) { linkOpen = 'empty'; return; }
    linkUrl = editor.getAttributes('link').href || ''; linkOpen = true;
  }
  function applyLink(e) {
    e.preventDefault();
    const url = linkUrl.trim();
    if (!url) run((c) => c.extendMarkRange('link').unsetLink());
    else run((c) => c.extendMarkRange('link').setLink({ href: /^https?:\/\//.test(url) ? url : 'https://' + url }));
    linkOpen = false;
  }
</script>

<!-- mousedown nesmí vzít editoru kurzor, jinak by se psaní a Enter po klepnutí na tlačítko ztrácely -->
<div class="tool" role="toolbar" aria-label="Formátování" tabindex="-1" onmousedown={(e) => e.preventDefault()}>
  <button type="button" class:on={is('bold')} onclick={() => run((c) => c.toggleBold())}><b>Tučně</b></button>
  <button type="button" class:on={is('underline')} onclick={() => run((c) => c.toggleUnderline())}><u>Podtržení</u></button>
  <button type="button" class:on={is('heading', { level: 3 })} onclick={() => run((c) => c.toggleHeading({ level: 3 }))}>Mezititulek</button>
  <button type="button" class:on={is('bulletList')} onclick={() => run((c) => c.toggleBulletList())}>• Odrážky</button>
  <button type="button" class:on={is('blockquote')} onclick={() => run((c) => c.toggleBlockquote())}>Citace</button>
  <button type="button" class:on={is('link')} onclick={openLink}>Odkaz</button>
  <button type="button" class:on={tableOpen} onclick={() => (tableOpen = !tableOpen)} disabled={is('table')}>▦ Tabulka</button>
  <button type="button" onclick={() => run((c) => c.undo())} aria-label="Vrátit zpět">↶ Zpět</button>
</div>
{#if linkOpen === 'empty'}
  <p class="hint">Nejdřív označte slova, ze kterých má být odkaz. <button type="button" class="linkbtn" onclick={() => (linkOpen = false)}>Rozumím</button></p>
{:else if linkOpen}
  <form class="row linkrow" onsubmit={applyLink}>
    <input class="field" bind:value={linkUrl} placeholder="Adresa, např. litvinovice.cz/zapisy" aria-label="Adresa odkazu" style="flex:1;min-width:200px">
    <button class="btn">Vložit</button>
    <button type="button" class="btn ghost" onclick={() => (linkOpen = false)}>Zrušit</button>
  </form>
{/if}
{#if tableOpen}
  <form class="row tablerow" onsubmit={insertTable}>
    <label>Řádků <input class="field num" type="number" min="1" max="30" bind:value={tRows}></label>
    <label>Sloupců <input class="field num" type="number" min="1" max="8" bind:value={tCols}></label>
    <label class="chk"><input type="checkbox" bind:checked={tHead}> První řádek je záhlaví</label>
    <button class="btn">Vložit tabulku</button>
    <button type="button" class="btn ghost" onclick={() => (tableOpen = false)}>Zrušit</button>
  </form>
{/if}
{#if is('table')}
  <div class="tool ttool" role="toolbar" aria-label="Úpravy tabulky" tabindex="-1" onmousedown={(e) => e.preventDefault()}>
    <span>Tabulka:</span>
    <button type="button" onclick={() => run((c) => c.addRowAfter())}>+ řádek</button>
    <button type="button" onclick={() => run((c) => c.addColumnAfter())}>+ sloupec</button>
    <button type="button" onclick={() => run((c) => c.deleteRow())}>− řádek</button>
    <button type="button" onclick={() => run((c) => c.deleteColumn())}>− sloupec</button>
    <button type="button" class:on={is('tableHeader')} onclick={() => run((c) => c.toggleHeaderRow())}>Záhlaví</button>
    <button type="button" class="del" onclick={() => run((c) => c.deleteTable())}>Smazat tabulku</button>
  </div>
{/if}
<div bind:this={el}></div>

<style>
  .tool { display: flex; gap: 6px; margin-bottom: 6px; flex-wrap: wrap; }
  .tool button { border: 1px solid var(--line); background: var(--bg); border-radius: 6px; padding: 5px 10px; font-size: 13.5px; }
  .tool button.on { background: var(--navy); color: #fff; border-color: var(--navy); }
  .hint { font-size: 13px; color: var(--warn); margin: 0 0 6px; }
  .linkrow, .tablerow { margin-bottom: 6px; }
  .tablerow label { display: flex; gap: 6px; align-items: center; font-size: 14px; }
  .tablerow .num { width: 70px; padding: 6px 8px; }
  .tablerow .chk input { width: 18px; height: 18px; accent-color: var(--accent); }
  .tool button:disabled { opacity: .45; cursor: default; }
  .ttool { align-items: center; background: var(--soft); border-radius: 8px; padding: 6px 8px; }
  .ttool span { font-size: 13px; font-weight: 600; color: var(--muted); }
  .ttool .del { color: var(--bad); border-color: var(--bad); }
  :global(.prose .selectedCell) { background: var(--bluesoft); }
  :global(.prose) { min-height: 220px; line-height: 1.65; }
  :global(.prose:focus) { outline: none; border-color: var(--link); }
  :global(.prose p) { margin: 0 0 10px; }
  :global(.prose h3) { font-family: var(--f-display); font-size: 18px; margin: 14px 0 6px; }
  :global(.prose blockquote) { border-left: 3px solid var(--accent); margin: 10px 0; padding-left: 12px; color: var(--muted); }
  :global(.prose p.is-editor-empty:first-child::before) { content: attr(data-placeholder); color: var(--muted); float: left; height: 0; pointer-events: none; }
</style>
