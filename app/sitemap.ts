import { MetadataRoute } from 'next';

// Always generate fresh, never freeze the sitemap at build time
export const dynamic = 'force-dynamic';

const baseUrl = 'https://solamo.pk';
const API = 'https://api.solamo.pk/api';
const PER_PAGE = 100;
const MAX_PAGES = 1000; // safety cap against infinite loops

// Helper to extract arrays safely
const extractArray = (resData: any): any[] => {
  if (Array.isArray(resData)) return resData;
  for (const key of ['data', 'categories', 'brands', 'vendors', 'products']) {
    if (resData && Array.isArray(resData[key])) return resData[key];
  }
  if (resData?.data && Array.isArray(resData.data.data)) return resData.data.data;
  return [];
};

const withPage = (endpoint: string, page: number): string =>
  `${endpoint}?page=${page}&per_page=${PER_PAGE}&limit=${PER_PAGE}`;

// Fetch every page of an endpoint
async function fetchAll(endpoint: string): Promise<any[]> {
  const all: any[] = [];
  const seenFirst = new Set<string>();
  let url: string | null = withPage(endpoint, 1);
  let page: number = 1;

  while (url !== null && page <= MAX_PAGES) {
    const res: Response = await fetch(url, { cache: 'no-store' });
    if (!res.ok) {
      console.error(`Failed ${url}: ${res.status}`);
      break;
    }

    const json: any = await res.json();
    const items: any[] = extractArray(json);
    if (items.length === 0) break;

    // Stop if the API ignores ?page and keeps returning the same data
    const first: string = JSON.stringify(items[0]?.id ?? items[0]?.slug ?? items[0]);
    if (seenFirst.has(first)) break;
    seenFirst.add(first);

    all.push(...items);

    const lastPage: number | null =
      json?.meta?.last_page ??
      json?.last_page ??
      json?.pagination?.total_pages ??
      json?.meta?.pagination?.total_pages ??
      null;

    const nextLink: string | null =
      json?.links?.next ?? json?.next_page_url ?? json?.next ?? null;

    if (nextLink) {
      url = nextLink; // follow the API's own next link
    } else if (lastPage !== null && page < lastPage) {
      url = withPage(endpoint, page + 1);
    } else {
      url = null; // no more pages
    }
    page++;
  }

  return all;
}

export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  // 1. Static public pages
  const staticRoutes: string[] = [
    '',
    '/shop',
    '/home',
    '/about-us',
    '/Become-a-seller',
    '/contact-us',
    '/wishlist',
    '/start',
  ];

  const staticPages: MetadataRoute.Sitemap = staticRoutes.map((route) => ({
    url: `${baseUrl}${route}`,
    lastModified: new Date(),
    changeFrequency: 'daily' as const,
    priority: route === '' ? 1.0 : 0.8,
  }));

  // 2. Fetch everything (one failure doesn't break the others)
  const safe = (name: string, p: Promise<any[]>): Promise<any[]> =>
    p.catch((e: unknown) => {
      console.error(`Failed fetching ${name}:`, e);
      return [] as any[];
    });

  const [categories, brands, vendors, products]: any[][] = await Promise.all([
    safe('categories', fetchAll(`${API}/categories`)),
    safe('brands', fetchAll(`${API}/brands`)),
    safe('vendors', fetchAll(`${API}/vendors`)),
    safe('products', fetchAll(`${API}/products`)),
  ]);

  // 3. Categories / brands / vendors
  const simplePages = (items: any[], prefix: string): MetadataRoute.Sitemap =>
    items
      .filter((i: any) => i?.slug)
      .map((i: any) => ({
        url: `${baseUrl}/${prefix}/${i.slug}`,
        lastModified: new Date(i.updated_at || Date.now()),
        changeFrequency: 'weekly' as const,
        priority: 0.7,
      }));

  const categoryPages: MetadataRoute.Sitemap = simplePages(categories, 'category');
  const brandPages: MetadataRoute.Sitemap = simplePages(brands, 'brand');
  const vendorPages: MetadataRoute.Sitemap = simplePages(vendors, 'vendor');

  // 4. All products
  const productPages: MetadataRoute.Sitemap = products.map((item: any) => {
    const storeSlug: string =
      item.store_slug || item.storeSlug || item.store?.slug || item.store_name || 'shop';
    const brandSlug: string =
      item.brand_slug || item.brandSlug || item.brand?.slug || item.brand_name || item.brandName || 'brand';
    const productSlug: string | number = item.slug || item.product_slug || item.id;

    return {
      url: `${baseUrl}/${storeSlug}/${brandSlug}/${productSlug}`,
      lastModified: new Date(item.updated_at || item.updatedAt || Date.now()),
      changeFrequency: 'daily' as const,
      priority: 0.9,
    };
  });

  console.log('Sitemap counts:', {
    categories: categoryPages.length,
    brands: brandPages.length,
    vendors: vendorPages.length,
    products: productPages.length,
  });

  return [
    ...staticPages,
    ...categoryPages,
    ...brandPages,
    ...vendorPages,
    ...productPages,
  ];
}