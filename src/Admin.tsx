import { useEffect, useMemo, useState } from 'react';
import type { Catalog, Product, Category } from './types';
import { ProductImage, Dialog, Icon } from './components';
import { sameProduct } from './product-match';
import { money } from './cart';
import ImageUpload, { preparePhoto } from './ImageUpload';
import { palette, colorHex } from './colors';
import { store } from './store.config';

const PAGE_SIZE = 20;

const blank: Product = {
  id: '',
  name: '',
  price: 0,
  categoryId: '',
  description: '',
  image: '',
  color: '',
  sizes: ['Única'],
  available: true,
  visible: true,
  demo: false,
};

const clean = (s: string) =>
  s.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase();

async function api(action: string, method = 'GET', data?: unknown) {
  const r = await fetch(`/api/admin?action=${action}`, {
    method,
    credentials: 'same-origin',
    headers: data ? { 'Content-Type': 'application/json' } : {},
    body: data ? JSON.stringify(data) : undefined,
  });
  const result = await r.json();
  if (!r.ok) throw new Error(result.error || 'No se pudo completar la operación.');
  return result;
}

export default function Admin() {
  const [session, setSession] = useState<{
    authenticated: boolean;
    configured: boolean;
    database: boolean;
  } | null>(null);
  const [catalog, setCatalog] = useState<Catalog>({ products: [], categories: [] });
  const [error, setError] = useState('');
  const [notice, setNotice] = useState('');
  const [busy, setBusy] = useState(false);

  const [tab, setTab] = useState<'products' | 'categories'>('products');
  const [search, setSearch] = useState('');
  const [categoryFilter, setCategoryFilter] = useState('all');
  const [statusFilter, setStatusFilter] = useState<'all' | 'visible' | 'hidden' | 'out'>('all');
  const [sortBy, setSortBy] = useState<'recent' | 'name' | 'low' | 'high'>('recent');
  const [page, setPage] = useState(1);

  const [product, setProduct] = useState<Product | null>(null);
  const [category, setCategory] = useState<Category | null>(null);
  const [preview, setPreview] = useState(false);

  async function refresh() {
    setCatalog(await api('catalog'));
  }

  useEffect(() => {
    api('session')
      .then(async (s) => {
        setSession(s);
        if (s.authenticated && s.database) await refresh();
      })
      .catch((e) => setError(e.message));
  }, []);

  async function run(work: () => Promise<void>) {
    setError('');
    setNotice('');
    setBusy(true);
    try {
      await work();
    } catch (e) {
      setError((e as Error).message);
    } finally {
      setBusy(false);
    }
  }

  async function importCatalog() {
    const response = await fetch('/catalog.json');
    if (!response.ok) throw new Error('No se pudo leer el catálogo inicial.');
    const initial: Catalog = await response.json();
    const existing: Catalog = await api('catalog');
    const categoryIds = new Map(existing.categories.map((c) => [c.name, c.id]));
    for (const c of initial.categories) {
      if (!categoryIds.has(c.name)) {
        await api('categories', 'POST', c);
        const updated: Catalog = await api('catalog');
        const match = updated.categories.find((item) => item.name === c.name);
        if (!match) throw new Error('No se pudo crear la categoría.');
        categoryIds.set(c.name, match.id);
      }
    }
    let added = 0;
    for (const p of initial.products) {
      if (existing.products.some((item) => sameProduct(item, p))) continue;
      const cat = initial.categories.find((c) => c.id === p.categoryId);
      await api('products', 'POST', { ...p, categoryId: categoryIds.get(cat?.name ?? '') });
      existing.products.push(p);
      added++;
    }
    await refresh();
    setPage(1);
    setNotice(added + ' productos importados. Ya puedes verlos en la tienda.');
  }

  async function upload(file: File) {
    const data = await preparePhoto(file);
    const result = await api('image', 'POST', { data, type: 'image/jpeg' });
    setProduct((p) => (p ? { ...p, image: result.url } : null));
    setNotice('Foto subida. Guarda el producto para publicarla.');
  }

  function deleteProduct(p: Product) {
    if (confirm('¿Eliminar ' + p.name + '? Esta acción no se puede deshacer.')) {
      void run(async () => {
        await api('products', 'DELETE', { id: p.id });
        await refresh();
        setProduct(null);
        setNotice('Producto eliminado.');
      });
    }
  }

  function toggleVisibility(p: Product) {
    void run(async () => {
      await api('products', 'PUT', { ...p, visible: !p.visible });
      await refresh();
      setNotice(
        !p.visible ? `"${p.name}" ahora está visible en la tienda.` : `"${p.name}" se ocultó de la tienda.`
      );
    });
  }

  const categoryNameById = useMemo(
    () => new Map(catalog.categories.map((c) => [c.id, c.name])),
    [catalog.categories]
  );

  const productCountByCategory = useMemo(() => {
    const map = new Map<string, number>();
    for (const p of catalog.products) {
      map.set(p.categoryId, (map.get(p.categoryId) || 0) + 1);
    }
    return map;
  }, [catalog.products]);

  const categoryScopedProducts = useMemo(() => {
    const q = clean(search.trim());
    return catalog.products.filter((p) => {
      if (categoryFilter !== 'all' && p.categoryId !== categoryFilter) return false;
      if (q && !clean(p.name + ' ' + p.description).includes(q)) return false;
      return true;
    });
  }, [catalog.products, categoryFilter, search]);

  const filteredProducts = useMemo(() => {
    const list = categoryScopedProducts.filter((p) => {
      if (statusFilter === 'visible' && !p.visible) return false;
      if (statusFilter === 'hidden' && p.visible) return false;
      if (statusFilter === 'out' && p.available) return false;
      return true;
    });

    if (sortBy === 'name') {
      return [...list].sort((a, b) => a.name.localeCompare(b.name, 'es'));
    }
    if (sortBy === 'low') {
      return [...list].sort((a, b) => a.price - b.price);
    }
    if (sortBy === 'high') {
      return [...list].sort((a, b) => b.price - a.price);
    }
    return list;
  }, [categoryScopedProducts, statusFilter, sortBy]);

  const totalPages = Math.max(1, Math.ceil(filteredProducts.length / PAGE_SIZE));
  const currentPage = Math.min(page, totalPages);
  const pageItems = filteredProducts.slice(
    (currentPage - 1) * PAGE_SIZE,
    currentPage * PAGE_SIZE
  );

  const visibleCount = categoryScopedProducts.filter((p) => p.visible).length;
  const hiddenCount = categoryScopedProducts.length - visibleCount;
  const outCount = categoryScopedProducts.filter((p) => !p.available).length;

  const alerts = (
    <>
      {error && (
        <p className="admin-error" role="alert">
          {error}
        </p>
      )}
      {notice && (
        <p className="admin-notice" role="status">
          {notice}
        </p>
      )}
    </>
  );

  return (
    <main className="admin-shell">
      <header className="admin-header">
        <a className="brand" href="/">
          <img src={store.logo} width="44" alt="" />
          <span>
            {store.name}
            <small>ADMINISTRACIÓN</small>
          </span>
        </a>
        <div className="admin-header-actions">
          <a className="text-link" href="/" target="_blank" rel="noreferrer">
            Ver tienda
          </a>
          {session?.authenticated && (
            <button
              className="button secondary header-logout"
              disabled={busy}
              onClick={() =>
                void run(async () => {
                  await api('logout', 'POST', {});
                  setSession(await api('session'));
                  setCatalog({ products: [], categories: [] });
                })
              }
            >
              Cerrar sesión
            </button>
          )}
        </div>
      </header>

      {!session ? (
        <>
          {alerts}
          <p>Cargando acceso…</p>
        </>
      ) : !session.authenticated ? (
        <section className="admin-login">
          <span className="eyebrow">MULTIDEPORTES INTERNACIONAL · ADMINISTRACIÓN</span>
          <h1>Tu equipo, en orden.</h1>
          <p>Ingresa para actualizar tu catálogo.</p>
          {alerts}
          {!session.configured && (
            <p className="demo-inline">
              Antes del primer acceso, configura MULTIDEPORTES_ADMIN_USER,
              MULTIDEPORTES_ADMIN_PASSWORD y la conexión de Supabase en las variables del servidor.
              Consulta la guía de administración.
            </p>
          )}
          <form
            onSubmit={(e) => {
              e.preventDefault();
              const data = new FormData(e.currentTarget);
              void run(async () => {
                await api('login', 'POST', {
                  username: data.get('username'),
                  password: data.get('password'),
                });
                const s = await api('session');
                setSession(s);
                if (s.database) await refresh();
              });
            }}
          >
            <label>
              Usuario
              <input
                name="username"
                autoComplete="username"
                placeholder="usuario o correo"
                required
              />
            </label>
            <label>
              Contraseña
              <input
                name="password"
                type="password"
                autoComplete="current-password"
                placeholder="••••••••"
                required
              />
            </label>
            <button className="button primary full" disabled={busy || !session.configured}>
              {busy ? 'Ingresando…' : 'Ingresar'}
            </button>
          </form>
        </section>
      ) : (
        <>
          {alerts}
          {!session.database ? (
            <p className="demo-inline">
              El acceso está configurado. Conecta Supabase y ejecuta setup.sql para administrar los
              productos.
            </p>
          ) : (
            <>
              <div className="admin-topbar">
                <div className="admin-tabs" role="tablist" aria-label="Secciones de administración">
                  <button
                    role="tab"
                    aria-selected={tab === 'products'}
                    className={tab === 'products' ? 'admin-tab active' : 'admin-tab'}
                    onClick={() => setTab('products')}
                  >
                    Productos <b>{catalog.products.length}</b>
                  </button>
                  <button
                    role="tab"
                    aria-selected={tab === 'categories'}
                    className={tab === 'categories' ? 'admin-tab active' : 'admin-tab'}
                    onClick={() => setTab('categories')}
                  >
                    Categorías <b>{catalog.categories.length}</b>
                  </button>
                </div>

                <div className="admin-quick-actions">
                  {tab === 'categories' ? (
                    <button
                      className="button primary"
                      onClick={() => {
                        setCategory({ id: '', name: '', subtitle: '' });
                        setError('');
                        setNotice('');
                      }}
                    >
                      + Nueva categoría
                    </button>
                  ) : (
                    <button
                      className="button primary"
                      onClick={() => {
                        setProduct({
                          ...blank,
                          categoryId:
                            (categoryFilter !== 'all' ? categoryFilter : catalog.categories[0]?.id) ||
                            '',
                        });
                        setError('');
                        setNotice('');
                      }}
                    >
                      + Nuevo producto
                    </button>
                  )}
                </div>
              </div>

              {tab === 'products' ? (
                <section aria-label="Gestión de productos">
                  <div className="admin-toolbar">
                    <label className="admin-search">
                      <Icon name="search" size={18} />
                      <input
                        aria-label="Buscar producto"
                        placeholder="Buscar producto por nombre o descripción..."
                        value={search}
                        onChange={(e) => {
                          setSearch(e.target.value);
                          setPage(1);
                        }}
                      />
                      {search && (
                        <button
                          type="button"
                          className="admin-clear"
                          aria-label="Limpiar búsqueda"
                          onClick={() => {
                            setSearch('');
                            setPage(1);
                          }}
                        >
                          ×
                        </button>
                      )}
                    </label>

                    <select
                      aria-label="Filtrar por categoría"
                      value={categoryFilter}
                      onChange={(e) => {
                        setCategoryFilter(e.target.value);
                        setPage(1);
                      }}
                    >
                      <option value="all">Todas las categorías ({catalog.categories.length})</option>
                      {catalog.categories.map((c) => (
                        <option key={c.id} value={c.id}>
                          {c.name} ({productCountByCategory.get(c.id) || 0})
                        </option>
                      ))}
                    </select>

                    <select
                      aria-label="Ordenar productos"
                      value={sortBy}
                      onChange={(e) => {
                        setSortBy(e.target.value as typeof sortBy);
                        setPage(1);
                      }}
                    >
                      <option value="recent">Más recientes primero</option>
                      <option value="name">Nombre (A–Z)</option>
                      <option value="low">Precio: menor a mayor</option>
                      <option value="high">Precio: mayor a menor</option>
                    </select>
                  </div>

                  <div className="admin-status-pills">
                    <span className="pills-label">Estado:</span>
                    <button
                      className={statusFilter === 'all' ? 'pill active' : 'pill'}
                      onClick={() => {
                        setStatusFilter('all');
                        setPage(1);
                      }}
                    >
                      Todos ({categoryScopedProducts.length})
                    </button>
                    <button
                      className={statusFilter === 'visible' ? 'pill active' : 'pill'}
                      onClick={() => {
                        setStatusFilter('visible');
                        setPage(1);
                      }}
                    >
                      Publicados ({visibleCount})
                    </button>
                    <button
                      className={statusFilter === 'hidden' ? 'pill active' : 'pill'}
                      onClick={() => {
                        setStatusFilter('hidden');
                        setPage(1);
                      }}
                    >
                      Ocultos ({hiddenCount})
                    </button>
                    <button
                      className={statusFilter === 'out' ? 'pill active' : 'pill'}
                      onClick={() => {
                        setStatusFilter('out');
                        setPage(1);
                      }}
                    >
                      Agotados ({outCount})
                    </button>
                  </div>

                  <div className="admin-results-bar">
                    <span>
                      Mostrando{' '}
                      {filteredProducts.length === 0
                        ? '0'
                        : `${(currentPage - 1) * PAGE_SIZE + 1}–${Math.min(
                            currentPage * PAGE_SIZE,
                            filteredProducts.length
                          )}`}{' '}
                      de {filteredProducts.length} productos
                    </span>
                    {(search || categoryFilter !== 'all' || statusFilter !== 'all') && (
                      <button
                        type="button"
                        className="reset-link"
                        onClick={() => {
                          setSearch('');
                          setCategoryFilter('all');
                          setStatusFilter('all');
                          setPage(1);
                        }}
                      >
                        Limpiar filtros
                      </button>
                    )}
                  </div>

                  <div className="admin-list">
                    {catalog.products.length === 0 ? (
                      <div className="admin-empty">
                        <p>Todavía no hay productos en la base de datos.</p>
                        <button
                          className="button secondary"
                          disabled={busy}
                          onClick={() => void run(importCatalog)}
                        >
                          {busy ? 'Procesando…' : 'Importar catálogo Multideportes'}
                        </button>
                      </div>
                    ) : pageItems.length === 0 ? (
                      <div className="admin-empty">
                        <p>No hay productos que coincidan con los filtros seleccionados.</p>
                      </div>
                    ) : (
                      pageItems.map((p) => (
                        <article className="admin-row" key={p.id}>
                          <ProductImage src={p.image} alt={p.name} />
                          <div className="admin-row-info">
                            <h3>{p.name}</h3>
                            <div className="admin-row-meta">
                              <strong>{p.sizes.length ? money(p.price) : 'Consultar precio'}</strong>
                              <span className="meta-cat">
                                {categoryNameById.get(p.categoryId) || 'Sin categoría'}
                              </span>
                              <span className={p.visible ? 'badge-ok' : 'badge-muted'}>
                                {p.visible ? 'Publicado' : 'Oculto'}
                              </span>
                              {!p.available && <span className="badge-warn">Agotado</span>}
                            </div>
                          </div>
                          <div className="admin-row-actions">
                            <button
                              className="button secondary"
                              disabled={busy}
                              onClick={() => toggleVisibility(p)}
                            >
                              {p.visible ? 'Ocultar' : 'Publicar'}
                            </button>
                            <button
                              className="button secondary"
                              onClick={() => {
                                setProduct({ ...p });
                                setError('');
                                setNotice('');
                              }}
                            >
                              Editar
                            </button>
                            <button
                              className="button danger"
                              disabled={busy}
                              onClick={() => deleteProduct(p)}
                            >
                              Eliminar<span className="sr-only"> {p.name}</span>
                            </button>
                          </div>
                        </article>
                      ))
                    )}
                  </div>

                  {totalPages > 1 && (
                    <nav className="admin-pagination" aria-label="Paginación de productos">
                      <button
                        className="button secondary"
                        disabled={currentPage <= 1}
                        onClick={() => {
                          setPage((p) => Math.max(1, p - 1));
                          window.scrollTo({ top: 0, behavior: 'smooth' });
                        }}
                      >
                        ← Anterior
                      </button>
                      <span>
                        Página {currentPage} de {totalPages}
                      </span>
                      <button
                        className="button secondary"
                        disabled={currentPage >= totalPages}
                        onClick={() => {
                          setPage((p) => Math.min(totalPages, p + 1));
                          window.scrollTo({ top: 0, behavior: 'smooth' });
                        }}
                      >
                        Siguiente →
                      </button>
                    </nav>
                  )}
                </section>
              ) : (
                <section aria-label="Gestión de categorías">
                  <div className="admin-list">
                    {catalog.categories.length === 0 ? (
                      <div className="admin-empty">
                        <p>No hay categorías creadas todavía.</p>
                      </div>
                    ) : (
                      catalog.categories.map((c) => {
                        const count = productCountByCategory.get(c.id) || 0;
                        return (
                          <div className="admin-row" key={c.id}>
                            <div className="admin-row-info">
                              <h3>{c.name}</h3>
                              <div className="admin-row-meta">
                                <span>{c.subtitle || 'Sin subtítulo'}</span>
                                <span className="badge-ok">{count} productos</span>
                              </div>
                            </div>
                            <div className="admin-row-actions">
                              <button
                                className="button secondary"
                                onClick={() => {
                                  setCategoryFilter(c.id);
                                  setTab('products');
                                  setPage(1);
                                }}
                              >
                                Ver productos
                              </button>
                              <button
                                className="button secondary"
                                onClick={() => {
                                  setCategory({ ...c });
                                  setError('');
                                  setNotice('');
                                }}
                              >
                                Editar
                              </button>
                            </div>
                          </div>
                        );
                      })
                    )}
                  </div>
                </section>
              )}
            </>
          )}
        </>
      )}

      {product && (
        <Dialog
          title={product.id ? 'Editar producto' : 'Nuevo producto'}
          onClose={() => {
            if (!busy) {
              setProduct(null);
              setPreview(false);
            }
          }}
        >
          <form
            className="admin-form"
            onSubmit={(e) => {
              e.preventDefault();
              void run(async () => {
                await api('products', product.id ? 'PUT' : 'POST', product);
                await refresh();
                setProduct(null);
                setPreview(false);
                if (!product.id) setPage(1);
                setNotice('Producto guardado.');
              });
            }}
          >
            {alerts}
            <label>
              Nombre
              <input
                required
                maxLength={200}
                value={product.name}
                onChange={(e) => setProduct({ ...product, name: e.target.value })}
              />
            </label>
            <div className="admin-columns">
              <label>
                Precio (S/)
                <input
                  type="number"
                  min="0"
                  max="999999"
                  step="0.01"
                  required
                  value={product.price}
                  onChange={(e) => setProduct({ ...product, price: Number(e.target.value) })}
                />
              </label>
              <label>
                Categoría
                <select
                  required
                  value={product.categoryId}
                  onChange={(e) => setProduct({ ...product, categoryId: e.target.value })}
                >
                  <option value="">Elige categoría</option>
                  {catalog.categories.map((c) => (
                    <option key={c.id} value={c.id}>
                      {c.name}
                    </option>
                  ))}
                </select>
              </label>
            </div>
            <label>
              Descripción
              <textarea
                maxLength={4000}
                rows={4}
                value={product.description}
                onChange={(e) => setProduct({ ...product, description: e.target.value })}
              />
            </label>
            <fieldset className="color-picker">
              <legend>Color del producto</legend>
              <p>Elige el tono que más se parece al producto.</p>
              <div className="color-options">
                {palette.map(([name, hex]) => (
                  <button
                    type="button"
                    key={name}
                    className={product.color === name ? 'chosen' : ''}
                    aria-pressed={product.color === name}
                    aria-label={'Color ' + name}
                    onClick={() => setProduct({ ...product, color: name })}
                  >
                    <span style={{ background: hex }} />
                    {name}
                  </button>
                ))}
              </div>
              <div className="selected-color">
                <span className="swatch" style={{ background: colorHex(product.color) }} />
                <strong>{product.color || 'Selecciona un color'}</strong>
              </div>
            </fieldset>
            <label>
              Opciones, separadas por coma (ejemplo: Única, Pequeño, Grande) (vacío para consultar)
              <input
                value={product.sizes.join(',')}
                onChange={(e) =>
                  setProduct({
                    ...product,
                    sizes: e.target.value.trim() ? e.target.value.split(',') : [],
                  })
                }
              />
            </label>
            <label>
              Etiqueta opcional
              <input
                maxLength={40}
                value={product.badge || ''}
                onChange={(e) => setProduct({ ...product, badge: e.target.value })}
              />
            </label>
            <div className="admin-checks">
              {(['visible', 'available', 'demo'] as const).map((key, i) => (
                <label key={key}>
                  <input
                    type="checkbox"
                    checked={product[key]}
                    onChange={(e) => setProduct({ ...product, [key]: e.target.checked })}
                  />
                  {['Mostrar en catálogo', 'Disponible para pedir', 'Producto de demostración'][i]}
                </label>
              ))}
            </div>
            <ImageUpload
              image={product.image}
              busy={busy}
              onFile={(file) => void run(() => upload(file))}
              onRemove={() => setProduct({ ...product, image: '' })}
            />
            <button
              type="button"
              className="button secondary"
              onClick={() => setPreview(!preview)}
            >
              Vista previa
            </button>
            {preview && (
              <article className="admin-preview">
                <ProductImage src={product.image} alt={product.name} />
                <h3>{product.name || 'Nombre del producto'}</h3>
                <strong>{product.sizes.length ? money(product.price) : 'Consultar precio'}</strong>
                <p>{product.description}</p>
                <p className="selected-color">
                  <span className="swatch" style={{ background: colorHex(product.color) }} />
                  Color: {product.color || 'Por elegir'}
                </p>
                <p>{product.sizes.join(' · ')}</p>
              </article>
            )}
            <div className="admin-heading">
              <button className="button primary" disabled={busy}>
                {busy ? 'Guardando…' : 'Guardar producto'}
              </button>
              {product.id && (
                <button
                  type="button"
                  className="button danger"
                  disabled={busy}
                  onClick={() => deleteProduct(product)}
                >
                  Eliminar producto
                </button>
              )}
            </div>
          </form>
        </Dialog>
      )}

      {category && (
        <Dialog
          title={category.id ? 'Editar categoría' : 'Nueva categoría'}
          onClose={() => {
            if (!busy) setCategory(null);
          }}
        >
          <form
            className="admin-form"
            onSubmit={(e) => {
              e.preventDefault();
              void run(async () => {
                await api('categories', category.id ? 'PUT' : 'POST', category);
                await refresh();
                setCategory(null);
                setNotice('Categoría guardada.');
              });
            }}
          >
            {alerts}
            <label>
              Nombre
              <input
                required
                maxLength={200}
                value={category.name}
                onChange={(e) => setCategory({ ...category, name: e.target.value })}
              />
            </label>
            <label>
              Subtítulo
              <input
                maxLength={200}
                value={category.subtitle}
                onChange={(e) => setCategory({ ...category, subtitle: e.target.value })}
              />
            </label>
            <div className="admin-heading">
              <button className="button primary" disabled={busy}>
                Guardar
              </button>
              {category.id && (
                <button
                  type="button"
                  className="button danger"
                  disabled={busy}
                  onClick={() => {
                    if (confirm(`¿Eliminar categoría ${category.name}?`)) {
                      void run(async () => {
                        await api('categories', 'DELETE', { id: category.id });
                        await refresh();
                        setCategory(null);
                        setNotice('Categoría eliminada.');
                      });
                    }
                  }}
                >
                  Eliminar
                </button>
              )}
            </div>
          </form>
        </Dialog>
      )}
    </main>
  );
}
