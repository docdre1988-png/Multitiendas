import type { Catalog } from './types.ts';

// An empty or invalid category is still a scoped link, never the full catalog.
export function sharedCategoryFromSearch(search: string): string | null {
  return new URLSearchParams(search).get('categoria');
}

export function categoryShareUrl(baseUrl: string, categoryId: string): string {
  if (!categoryId) throw new Error('Selecciona una categoría para compartir.');
  const url = new URL('/', baseUrl);
  url.searchParams.set('categoria', categoryId);
  return url.href;
}

export function scopeCatalog(catalog: Catalog, categoryId: string | null): Catalog {
  if (categoryId === null) return catalog;
  const categories = catalog.categories.filter(c => c.id === categoryId);
  return {
    categories,
    products: categories.length ? catalog.products.filter(p => p.visible && p.categoryId === categoryId) : [],
  };
}

export function catalogCartKey(storeId: string, categoryId: string | null): string {
  return categoryId === null ? `${storeId}:cart:v1` : `${storeId}:category:${encodeURIComponent(categoryId)}:cart:v1`;
}
