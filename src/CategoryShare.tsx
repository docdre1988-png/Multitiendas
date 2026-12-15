import { useRef, useState } from 'react';
import { Dialog, Icon } from './components';
import { categoryShareUrl } from './category-sharing';
import type { Category } from './types';
import { store } from './store.config';

export function CategoryShare({ category }: { category: Category }) {
  const [open, setOpen] = useState(false);
  const [message, setMessage] = useState('');
  const [busy, setBusy] = useState(false);
  const input = useRef<HTMLInputElement>(null);
  const url = categoryShareUrl(window.location.href, category.id);
  const title = `${category.name} · ${store.name}`;
  const text = `Descubre ${category.name} en ${store.name}.`;
  const whatsapp = `https://wa.me/?text=${encodeURIComponent(`${text}\n${url}`)}`;

  async function copy() {
    try {
      await navigator.clipboard.writeText(url);
      setMessage('Enlace copiado. Ya puedes pegarlo en tu mensaje.');
    } catch {
      input.current?.focus();
      input.current?.select();
      setMessage('Selecciona y copia el enlace de arriba para compartirlo.');
    }
  }

  async function share() {
    setBusy(true);
    try {
      await navigator.share({ title, text, url });
      setMessage('Enlace compartido.');
    } catch (error) {
      if (!(error instanceof Error && error.name === 'AbortError')) {
        setMessage('Puedes copiar el enlace o compartirlo por WhatsApp.');
      }
    } finally { setBusy(false); }
  }

  return <>
    <button className="button secondary category-share-button" onClick={() => { setMessage(''); setOpen(true); }}>
      <Icon name="share" size={19}/>Compartir categoría
    </button>
    {open && <Dialog title="Compartir categoría" onClose={() => setOpen(false)}>
      <div className="category-share-dialog">
        <h2>{category.name}</h2>
        <p>Quien abra este enlace verá únicamente los productos de esta categoría.</p>
        <label>Enlace de la categoría<input ref={input} type="url" readOnly value={url} onFocus={e => e.currentTarget.select()}/></label>
        <div className="category-share-actions">
          <button className="button primary" onClick={() => void copy()}>Copiar enlace</button>
          <a className="button secondary" href={whatsapp} target="_blank" rel="noopener noreferrer"><Icon name="chat" size={19}/>WhatsApp</a>
          {typeof navigator.share === 'function' && <button className="button secondary" disabled={busy} onClick={() => void share()}><Icon name="share" size={19}/>{busy ? 'Abriendo…' : 'Más opciones'}</button>}
        </div>
        <p className="share-status" role="status" aria-live="polite">{message}</p>
      </div>
    </Dialog>}
  </>;
}
