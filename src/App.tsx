import { useEffect, useState } from 'react';
import { store } from './store.config';
import type { Catalog, Product, CartItem } from './types';
import { money, normalizeCart, subtotal, whatsappLink, lineKey, MAX_QUANTITY } from './cart';
import { Dialog, Icon, ProductImage } from './components';
import { CategoryShare } from './CategoryShare';
import { scopeCatalog, sharedCategoryFromSearch, catalogCartKey } from './category-sharing';

const INITIAL_VISIBLE = 16;

const clean = (s: string) =>
  s.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase();

const contact = `https://wa.me/${store.whatsapp}?text=${encodeURIComponent(
  '¡Hola, Multideportes! Quiero consultar sobre sus productos deportivos.'
)}`;

const discountPercent = (p: Product) =>
  p.originalPrice && p.originalPrice > p.price
    ? Math.round(((p.originalPrice - p.price) / p.originalPrice) * 100)
    : 0;

function Detail({ p, add }: { p: Product; add: (p: Product, s: string) => void }) {
  const [photo, setPhoto] = useState(p.image);
  const [size, setSize] = useState(p.sizes[0] || 'Estándar');
  const [expanded, setExpanded] = useState(false);
  const pct = discountPercent(p);
  const isLong = p.description.length > 180 || p.description.split(/\r?\n/).length > 4;

  return (
    <div className="product-detail">
      <div>
        <div className="detail-image">
          <ProductImage src={photo} alt={p.name} />
          {pct > 0 && <span className="discount-pill">-{pct}%</span>}
        </div>
        <div className="thumbnails">
          {(p.images?.length ? p.images : [p.image]).map((s, i) => (
            <button
              key={s}
              className={photo === s ? 'selected' : ''}
              aria-label={`Ver foto ${i + 1}`}
              onClick={() => setPhoto(s)}
            >
              <ProductImage src={s} alt="" />
            </button>
          ))}
        </div>
      </div>

      <div className="detail-copy">
        <span className="eyebrow">EQUÍPATE PARA MÁS</span>
        <h2>{p.name}</h2>
        <div className="detail-price-row">
          <p className="detail-price">
            {p.originalPrice && <del>{money(p.originalPrice)}</del>} {money(p.price)}
          </p>
          {pct > 0 && <span className="save-pill">Ahorra {money(p.originalPrice! - p.price)}</span>}
        </div>
        <span className={p.available ? 'stock-label' : 'stock-label out'}>
          <i className="stock-dot" />
          {p.available ? 'Disponible para envío inmediato' : 'Agotado'}
        </span>
        <div className="description-box">
          <p className={isLong && !expanded ? 'description clamped' : 'description'}>
            {p.description}
          </p>
          {isLong && (
            <button
              type="button"
              className="description-toggle"
              aria-expanded={expanded}
              onClick={() => setExpanded((v) => !v)}
            >
              {expanded ? 'Ver menos' : 'Ver más'}
            </button>
          )}
        </div>
        {p.color && <p className="detail-color">Colores publicados: {p.color}</p>}
        <fieldset className="size-picker">
          <legend>Opción / Talla</legend>
          {(p.sizes.length ? p.sizes : ['Estándar']).map((s) => (
            <button
              key={s}
              aria-pressed={s === size}
              className={s === size ? 'selected' : ''}
              onClick={() => setSize(s)}
            >
              {s}
            </button>
          ))}
        </fieldset>
        <button className="button primary full" disabled={!p.available} onClick={() => add(p, size)}>
          <Icon name="bag" />
          Agregar al pedido
        </button>
        <p className="small muted">
          Confirmamos opciones, precio y disponibilidad por WhatsApp antes de tu compra.
        </p>
      </div>
    </div>
  );
}

export default function App() {
  const [shared] = useState(() => sharedCategoryFromSearch(location.search));
  const [data, setData] = useState<Catalog | null>(null);
  const [error, setError] = useState(false);
  const [attempt, setAttempt] = useState(0);
  const [category, setCategory] = useState(shared || 'all');
  const [query, setQuery] = useState('');
  const [sort, setSort] = useState('featured');
  const [onlyDeals, setOnlyDeals] = useState(false);
  const [visibleLimit, setVisibleLimit] = useState(INITIAL_VISIBLE);
  const [menu, setMenu] = useState(false);
  const [selected, setSelected] = useState<Product | null>(null);
  const [bag, setBag] = useState(false);
  const [cart, setCart] = useState<CartItem[]>([]);
  const [notice, setNotice] = useState('');
  const key = catalogCartKey(store.id, shared);

  useEffect(() => {
    const controller = new AbortController();
    setError(false);
    (async () => {
      let catalog: Catalog;
      try {
        const r = await fetch(
          '/api/admin?action=public' + (shared ? '&categoria=' + encodeURIComponent(shared) : ''),
          { signal: controller.signal }
        );
        if (!r.ok) throw Error();
        const d = await r.json();
        if (d.demo || !Array.isArray(d.products)) throw Error();
        catalog = d;
      } catch {
        const r = await fetch('/catalog.json', { signal: controller.signal });
        if (!r.ok) throw Error();
        catalog = await r.json();
      }
      if (controller.signal.aborted) return;
      catalog = scopeCatalog(catalog, shared);
      setData(catalog);
      try {
        setCart(normalizeCart(JSON.parse(localStorage.getItem(key) || '[]'), catalog.products));
      } catch {
        setCart([]);
      }
    })().catch(() => {
      if (!controller.signal.aborted) setError(true);
    });
    return () => controller.abort();
  }, [attempt, key, shared]);

  useEffect(() => {
    if (data) {
      try {
        localStorage.setItem(key, JSON.stringify(cart));
      } catch {
        // ignore storage errors
      }
    }
  }, [cart, data, key]);

  useEffect(() => {
    if (notice) {
      const t = setTimeout(() => setNotice(''), 3000);
      return () => clearTimeout(t);
    }
  }, [notice]);

  useEffect(() => {
    const close = (e: KeyboardEvent) => {
      if (e.key === 'Escape') setMenu(false);
    };
    window.addEventListener('keydown', close);
    return () => window.removeEventListener('keydown', close);
  }, []);

  useEffect(() => {
    setVisibleLimit(INITIAL_VISIBLE);
  }, [category, query, sort, onlyDeals]);

  const products = data?.products || [];
  const categories = data?.categories || [];

  const filtered = products
    .filter(
      (p) =>
        p.visible &&
        (category === 'all' || p.categoryId === category) &&
        (!onlyDeals || Boolean(p.originalPrice && p.originalPrice > p.price) || p.badge === 'Oferta') &&
        clean(p.name + ' ' + p.description).includes(clean(query))
    )
    .sort((a, b) =>
      sort === 'low' ? a.price - b.price : sort === 'high' ? b.price - a.price : 0
    );

  const choose = (id: string) => {
    setCategory(shared || id);
    setQuery('');
    setMenu(false);
    document.getElementById('catalogo')?.scrollIntoView({
      behavior: matchMedia('(prefers-reduced-motion: reduce)').matches ? 'instant' : 'smooth',
    });
  };

  const add = (p: Product, size: string) => {
    setCart((c) => normalizeCart([...c, { productId: p.id, size, quantity: 1 }], products));
    setSelected(null);
    setNotice('Producto agregado a tu pedido');
  };

  const count = cart.reduce((s, p) => s + p.quantity, 0);
  const active = categories.find((c) => c.id === category);
  const change = (item: CartItem, n: number) =>
    setCart((c) =>
      normalizeCart(
        c.flatMap((x) => (lineKey(x) === lineKey(item) ? (n > 0 ? [{ ...x, quantity: n }] : []) : [x])),
        products
      )
    );

  const hero = products.find((p) => p.sourceId === '30') || products[0];
  const categoryCount = (id: string) => products.filter((p) => p.visible && p.categoryId === id).length;

  return (
    <>
      <a className="skip-link" href="#catalogo">
        Ir al catálogo
      </a>

      <div className="announcement-bar">
        <div className="container announcement-inner">
          <span>VENTA POR MAYOR Y MENOR · RUC 20606568917</span>
          <span>LIMA CONTRA ENTREGA · PROVINCIAS POR SHALOM</span>
          <a href={contact} target="_blank" rel="noreferrer">
            Asesoría directa: +51 934 544 054
          </a>
        </div>
      </div>

      <header className="nav-shell">
        <nav className="navbar container" aria-label="Navegación principal">
          <a className="brand" href="/">
            <img src={store.logo} alt="Multideportes Internacional" />
            <span>
              MULTIDEPORTES<small>INTERNACIONAL</small>
            </span>
          </a>

          <label className="header-search">
            <Icon name="search" size={18} />
            <input
              aria-label="Buscar en el catálogo"
              placeholder="Busca mancuernas, pelotas, guantes, natación..."
              value={query}
              onChange={(e) => {
                setQuery(e.target.value);
                if (e.target.value.trim().length === 1) {
                  document.getElementById('catalogo')?.scrollIntoView({
                    behavior: matchMedia('(prefers-reduced-motion: reduce)').matches
                      ? 'instant'
                      : 'smooth',
                  });
                }
              }}
            />
            {query && (
              <button
                type="button"
                className="clear-search"
                aria-label="Limpiar búsqueda"
                onClick={() => setQuery('')}
              >
                ×
              </button>
            )}
          </label>

          <div className="desktop-nav">
            <a href="#catalogo" onClick={() => choose('all')}>
              Catálogo
            </a>
            <a href="#disciplinas">Deportes</a>
            <a href="#nosotros">Nosotros</a>
          </div>

          <button
            className="bag-button"
            onClick={() => setBag(true)}
            aria-label={`Abrir pedido, ${count} productos`}
          >
            <Icon name="bag" />
            <span>Mi pedido</span>
            <b>{count}</b>
          </button>

          <button
            className="icon-button menu-toggle"
            aria-label="Abrir menú"
            aria-expanded={menu}
            onClick={() => setMenu(!menu)}
          >
            <Icon name={menu ? 'close' : 'menu'} />
          </button>
        </nav>

        {!shared && categories.length > 0 && (
          <div className="league-strip">
            <div className="container league-strip-inner">
              <button
                className={category === 'all' ? 'active' : ''}
                onClick={() => choose('all')}
              >
                Todo el catálogo
              </button>
              {categories.map((c) => (
                <button
                  key={c.id}
                  className={category === c.id ? 'active' : ''}
                  onClick={() => choose(c.id)}
                >
                  {c.name}
                </button>
              ))}
            </div>
          </div>
        )}

        {menu && (
          <div className="mobile-menu">
            <button onClick={() => choose('all')}>Todo el catálogo</button>
            {categories.map((c) => (
              <button key={c.id} onClick={() => choose(c.id)}>
                {c.name}
              </button>
            ))}
          </div>
        )}
      </header>

      <main>
        {!shared && (
          <>
            <section className="sport-hero">
              <div className="hero-grid-bg" aria-hidden="true" />
              <div className="hero-track" aria-hidden="true" />
              <div className="container hero-layout">
                <div className="hero-copy">
                  <span className="eyebrow">
                    <i /> COLECCIÓN OFICIAL · EQUIPO DEPORTIVO
                  </span>
                  <h1>
                    ENTRENA FUERTE.
                    <em>COMPITE MEJOR.</em>
                  </h1>
                  <p>
                    Implementos seleccionados de nuestro inventario para fitness, fútbol,
                    natación, boxeo, vóley y deporte infantil con despacho a todo el Perú.
                  </p>
                  <div className="hero-buttons">
                    <a className="button primary" href="#catalogo">
                      Ver catálogo
                    </a>
                    <a className="button outline" href={contact} target="_blank" rel="noreferrer">
                      Cotizar por WhatsApp
                    </a>
                  </div>
                  <div className="hero-stats">
                    <div>
                      <strong>9</strong>
                      <span>Disciplinas</span>
                    </div>
                    <div>
                      <strong>20+</strong>
                      <span>Equipos listos</span>
                    </div>
                    <div>
                      <strong>24h</strong>
                      <span>Atención directa</span>
                    </div>
                  </div>
                </div>

                <div className="hero-product">
                  <span className="hero-word" aria-hidden="true">
                    PRO GEAR
                  </span>
                  <div className="hero-disc" />
                  {hero && (
                    <button
                      className="hero-product-button"
                      onClick={() => setSelected(hero)}
                      aria-label={`Ver ${hero.name}`}
                    >
                      <span className="hero-gear-tag">DESTACADO DE LA SEMANA</span>
                      <img src={hero.image} alt={hero.name} />
                    </button>
                  )}
                  <div className="hero-product-label">
                    <span>EQUIPO EN STOCK</span>
                    <strong>{hero?.name || 'Tu equipo empieza aquí'}</strong>
                    <div className="hero-price-inline">
                      {hero?.originalPrice && <del>{money(hero.originalPrice)}</del>}
                      {hero && <b>{money(hero.price)}</b>}
                    </div>
                  </div>
                  <span className="hero-vertical">FUERZA · CONSTANCIA · ACTITUD</span>
                </div>
              </div>
            </section>

            <div className="ticker" aria-hidden="true">
              <div>
                {Array.from({ length: 4 }, (_, i) => (
                  <span key={i}>
                    ENTRENA CON PROPÓSITO <b>✦</b> JUEGA SIN LÍMITES <b>✦</b> MULTIDEPORTES
                    INTERNACIONAL <b>✦</b>{' '}
                  </span>
                ))}
              </div>
            </div>

            <section className="disciplines container" id="disciplinas">
              <div className="section-heading">
                <div>
                  <span className="eyebrow accent">COMPRA POR DISCIPLINA</span>
                  <h2>Elige tu deporte.</h2>
                </div>
                <a href="#catalogo" className="text-link" onClick={() => choose('all')}>
                  Ver todo el catálogo →
                </a>
              </div>

              <div className="sport-categories">
                {categories.map((c, i) => {
                  const p = products.find((item) => item.categoryId === c.id);
                  const isActive = category === c.id;
                  return (
                    <button
                      key={c.id}
                      className={isActive ? 'sport-tile active' : 'sport-tile'}
                      onClick={() => choose(c.id)}
                    >
                      <div className="category-picture">
                        {p && <ProductImage src={p.image} alt="" />}
                        <span>
                          {
                            [
                              'AGUA',
                              'FUERZA',
                              'CANCHA',
                              'JUEGO',
                              'COMBATE',
                              'VUELO',
                              'PRECISIÓN',
                              'BALANCE',
                              'EXPLORA',
                            ][i]
                          }
                        </span>
                      </div>
                      <h3>{c.name}</h3>
                      <p>{c.subtitle}</p>
                    </button>
                  );
                })}
              </div>
            </section>
          </>
        )}

        <section className="catalog-section container" id="catalogo">
          <div className="section-heading catalog-head">
            <div>
              <span className="eyebrow accent">CATÁLOGO MULTIDEPORTES</span>
              <h2>{active?.name || 'Equípate para tu próximo reto.'}</h2>
            </div>
            <div className="catalog-head-right">
              <select
                aria-label="Ordenar productos"
                value={sort}
                onChange={(e) => setSort(e.target.value)}
              >
                <option value="featured">Ordenar: Destacados</option>
                <option value="low">Precio: Menor a mayor</option>
                <option value="high">Precio: Mayor a menor</option>
              </select>
              {active && <CategoryShare category={active} />}
            </div>
          </div>

          {shared && (
            <a className="text-link shared-back" href="/">
              ← Ver catálogo completo
            </a>
          )}

          <div className="catalog-shell">
            {!shared && (
              <aside className="filter-rail" aria-label="Filtros del catálogo">
                <div className="filter-group">
                  <h3>Categorías</h3>
                  <button
                    className={category === 'all' ? 'rail-item active' : 'rail-item'}
                    onClick={() => setCategory('all')}
                  >
                    <span>Todas las disciplinas</span>
                    <b>{products.filter((p) => p.visible).length}</b>
                  </button>
                  {categories.map((c) => (
                    <button
                      key={c.id}
                      className={category === c.id ? 'rail-item active' : 'rail-item'}
                      onClick={() => setCategory(c.id)}
                    >
                      <span>{c.name}</span>
                      <b>{categoryCount(c.id)}</b>
                    </button>
                  ))}
                </div>

                <div className="filter-group">
                  <h3>Promociones</h3>
                  <label className="deal-toggle">
                    <input
                      type="checkbox"
                      checked={onlyDeals}
                      onChange={(e) => setOnlyDeals(e.target.checked)}
                    />
                    <span>Solo ofertas y descuentos</span>
                  </label>
                </div>
              </aside>
            )}

            <div className="catalog-main">
              <div className="mobile-filter-bar">
                <div className="category-tabs" aria-label="Categorías">
                  {!shared && (
                    <button
                      className={category === 'all' ? 'active' : ''}
                      onClick={() => setCategory('all')}
                    >
                      Todos
                    </button>
                  )}
                  {categories.map((c) => (
                    <button
                      key={c.id}
                      aria-pressed={category === c.id}
                      className={category === c.id ? 'active' : ''}
                      onClick={() => setCategory(c.id)}
                    >
                      {c.name}
                    </button>
                  ))}
                </div>
              </div>

              <div className="results-bar" aria-live="polite">
                <span>
                  {data ? `${filtered.length} productos disponibles` : 'Preparando tu equipo…'}
                </span>
                {(query || onlyDeals || (!shared && category !== 'all')) && (
                  <button
                    type="button"
                    className="reset-inline"
                    onClick={() => {
                      setQuery('');
                      setOnlyDeals(false);
                      setCategory(shared || 'all');
                    }}
                  >
                    Limpiar filtros
                  </button>
                )}
              </div>

              {error ? (
                <div className="empty-state">
                  <h3>No pudimos cargar los productos</h3>
                  <button className="button primary" onClick={() => setAttempt((n) => n + 1)}>
                    Reintentar
                  </button>
                </div>
              ) : !data ? (
                <div className="product-grid">
                  {[1, 2, 3, 4].map((n) => (
                    <div className="skeleton" key={n} />
                  ))}
                </div>
              ) : !filtered.length ? (
                <div className="empty-state">
                  <h3>No encontramos productos</h3>
                  <p>Prueba con otro término o restablece los filtros activos.</p>
                  <button
                    className="button primary"
                    onClick={() => {
                      setQuery('');
                      setOnlyDeals(false);
                      setCategory(shared || 'all');
                    }}
                  >
                    Restablecer filtros
                  </button>
                </div>
              ) : (
                <>
                  <div className="product-grid">
                    {filtered.slice(0, visibleLimit).map((p, idx) => {
                      const pct = discountPercent(p);
                      const isDeal = pct > 0 || p.badge === 'Oferta';
                      return (
                        <article
                          className="product-card"
                          style={{ animationDelay: `${Math.min(idx * 35, 280)}ms` }}
                          key={p.id}
                        >
                          <button
                            className="product-photo"
                            aria-label={`Ver ${p.name}`}
                            onClick={() => setSelected(p)}
                          >
                            <ProductImage src={p.image} alt={p.name} />
                            {(p.badge || pct > 0) && (
                              <span className={isDeal ? 'product-badge deal' : 'product-badge'}>
                                {pct > 0 ? `-${pct}% OFERTA` : p.badge}
                              </span>
                            )}
                            <span className="quick-view">VISTA RÁPIDA</span>
                          </button>

                          <div className="product-body">
                            <div className="product-meta">
                              {categories.find((c) => c.id === p.categoryId)?.name}
                            </div>
                            <h3>
                              <button onClick={() => setSelected(p)}>{p.name}</button>
                            </h3>
                            <div className="card-bottom">
                              <div className="price-stack">
                                <strong>{money(p.price)}</strong>
                                {p.originalPrice && <del>{money(p.originalPrice)}</del>}
                              </div>
                              <button
                                className="add-button"
                                disabled={!p.available}
                                aria-label={`Elegir ${p.name}`}
                                onClick={() => setSelected(p)}
                              >
                                <Icon name="bag" size={18} />
                              </button>
                            </div>
                          </div>
                        </article>
                      );
                    })}
                  </div>
                  {filtered.length > visibleLimit && (
                    <div className="load-more-wrap">
                      <p className="load-more-count">
                        Mostrando {Math.min(visibleLimit, filtered.length)} de {filtered.length} productos
                      </p>
                      <button
                        type="button"
                        className="button primary load-more-button"
                        onClick={() => setVisibleLimit((n) => n + INITIAL_VISIBLE)}
                      >
                        Cargar más productos ({filtered.length - visibleLimit} restantes)
                      </button>
                    </div>
                  )}
                </>
              )}
            </div>
          </div>
        </section>

        {!shared && (
          <section className="about-section" id="nosotros">
            <div className="container about-grid">
              <div>
                <span className="eyebrow">EL DEPORTE NOS MUEVE</span>
                <h2>
                  NO ES SOLO EQUIPO.
                  <br />
                  <em>ES LO QUE HACES CON ÉL.</em>
                </h2>
                <p>
                  Equipamos tu pasión por el deporte. Accesorios e implementos para entrenar,
                  competir y disfrutar, con venta por mayor y menor desde Lima para todo el Perú.
                </p>
                <a className="button primary" href={contact} target="_blank" rel="noreferrer">
                  Conoce más de nosotros
                </a>
              </div>
              <div className="brand-panel">
                <img src={store.logo} alt="Multideportes Internacional" />
                <span>CONTIGO EN CADA MOVIMIENTO.</span>
              </div>
            </div>
          </section>
        )}

        <section className="service-strip container" id="contacto">
          <article>
            <Icon name="bag" />
            <h3>Mayor y menor</h3>
            <p>Equipa tu entrenamiento, academia o equipo. Consulta nuestras opciones.</p>
          </article>
          <article>
            <Icon name="share" />
            <h3>Enviamos a todo el Perú</h3>
            <p>
              Delivery en Lima contra entrega. Provincias por Shalom, previo pago; embalaje y
              traslado a agencia gratis.
            </p>
          </article>
          <article>
            <Icon name="chat" />
            <h3>Atención que acompaña</h3>
            <p>
              Te ayudamos a elegir. Escríbenos al{' '}
              <a href={contact} target="_blank" rel="noreferrer">
                934 544 054
              </a>
              .
            </p>
          </article>
        </section>
      </main>

      <footer className="footer">
        <div className="container footer-main">
          <a className="brand" href="/">
            <img src={store.logo} alt="" />
            <span>
              MULTIDEPORTES<small>INTERNACIONAL</small>
            </span>
          </a>
          <div>
            <h3>Explora</h3>
            <a href="#catalogo">Catálogo</a>
            <a href="#disciplinas">Deportes</a>
            <a href="/admin">Administrar tienda</a>
          </div>
          <div>
            <h3>Conecta</h3>
            <a href={store.facebook} target="_blank" rel="noreferrer">
              Facebook
            </a>
            <a href={store.instagram} target="_blank" rel="noreferrer">
              Instagram
            </a>
            <a href={store.tiktok} target="_blank" rel="noreferrer">
              TikTok
            </a>
            <a href={store.threads} target="_blank" rel="noreferrer">
              Threads
            </a>
          </div>
          <div>
            <h3>Estamos cerca</h3>
            <a href={contact} target="_blank" rel="noreferrer">
              WhatsApp · 934 544 054
            </a>
            <a href={store.maps} target="_blank" rel="noreferrer">
              Ubicación en Google Maps
            </a>
            <span>Venta por mayor y menor</span>
          </div>
        </div>
        <div className="container footer-bottom">
          <span>© {new Date().getFullYear()} Multideportes Internacional SAC</span>
          <span>HECHOS PARA MOVERTE.</span>
        </div>
      </footer>

      <a
        className="floating-contact"
        href={contact}
        target="_blank"
        rel="noreferrer"
        aria-label="Consultar por WhatsApp"
      >
        <Icon name="chat" />
      </a>

      <div role="status" className={notice ? 'toast visible' : 'toast'}>
        {notice}
      </div>

      {selected && (
        <Dialog title="Tu próximo equipo" onClose={() => setSelected(null)}>
          <Detail key={selected.id} p={selected} add={add} />
        </Dialog>
      )}

      {bag && (
        <Dialog title={`Mi pedido (${count})`} drawer onClose={() => setBag(false)}>
          {cart.length ? (
            <>
              <div className="cart-items">
                {cart.map((item) => {
                  const p = products.find((prod) => prod.id === item.productId)!;
                  return (
                    <div className="cart-item" key={lineKey(item)}>
                      <ProductImage src={p.image} alt={p.name} />
                      <div>
                        <h3>{p.name}</h3>
                        <p>{item.size}</p>
                        <strong>{money(p.price * item.quantity)}</strong>
                        <div className="cart-controls">
                          <button
                            aria-label={`Reducir ${p.name}`}
                            onClick={() => change(item, item.quantity - 1)}
                          >
                            −
                          </button>
                          <span>{item.quantity}</span>
                          <button
                            aria-label={`Aumentar ${p.name}`}
                            disabled={
                              item.quantity >= MAX_QUANTITY ||
                              (p.stock !== undefined && item.quantity >= p.stock)
                            }
                            onClick={() => change(item, item.quantity + 1)}
                          >
                            +
                          </button>
                          <button onClick={() => change(item, 0)}>Quitar</button>
                        </div>
                      </div>
                    </div>
                  );
                })}
              </div>
              <div className="cart-summary">
                <div className="subtotal">
                  <span>Subtotal</span>
                  <strong>{money(subtotal(cart, products))}</strong>
                </div>
                <p>Confirmamos stock, opciones y envío antes del pago.</p>
                <a
                  className="button primary full"
                  href={whatsappLink(store.whatsapp, store.name, cart, products)}
                  target="_blank"
                  rel="noreferrer"
                >
                  <Icon name="chat" />
                  Consultar pedido por WhatsApp
                </a>
              </div>
            </>
          ) : (
            <div className="empty-state">
              <Icon name="bag" size={48} />
              <h2>
                Tu próximo reto
                <br />
                empieza aquí.
              </h2>
              <p>Agrega el equipo que necesitas.</p>
              <button
                className="button primary"
                onClick={() => {
                  setBag(false);
                  choose('all');
                }}
              >
                Explorar productos
              </button>
            </div>
          )}
        </Dialog>
      )}
    </>
  );
}
