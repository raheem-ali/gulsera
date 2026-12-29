// Talks to the Laravel API with Sanctum cookie login.
export const API_URL = (process.env.NEXT_PUBLIC_API_URL ?? "http://localhost:8000/api/v1").replace(/\/$/, "");
export const DASHBOARD_URL = process.env.NEXT_PUBLIC_DASHBOARD_URL ?? "http://localhost:3001";

export class ApiError extends Error {
  constructor(message: string, public status = 0, public fieldErrors: Record<string, string> = {}) { super(message); }
}

const xsrf = () => decodeURIComponent(document.cookie.match(/(?:^|; )XSRF-TOKEN=([^;]*)/)?.[1] ?? "");

export async function api<T = any>(path: string, method = "GET", body?: unknown): Promise<T> {
  const offline = () => { throw new ApiError("Could not reach the server. Check your connection and try again."); };
  if (method !== "GET") await fetch(API_URL.replace(/\/api(\/v1)?$/, "") + "/sanctum/csrf-cookie", { credentials: "include" }).catch(offline);
  const res = await fetch(API_URL + path, {
    method, credentials: "include", cache: "no-store",
    headers: { Accept: "application/json", ...(body ? { "Content-Type": "application/json" } : {}), ...(method !== "GET" ? { "X-XSRF-TOKEN": xsrf() } : {}) },
    body: body ? JSON.stringify(body) : undefined,
  }).catch(offline);
  const data = res.status === 204 ? null : await res.json().catch(() => null);
  if (!res.ok) {
    const errors = Object.fromEntries(Object.entries(data?.errors ?? {}).map(([k, v]) => [k, String(Array.isArray(v) ? v[0] : v)]));
    throw new ApiError(Object.values(errors)[0] ?? data?.message ?? "Something went wrong. Please try again.", res.status, errors);
  }
  return data as T;
}
