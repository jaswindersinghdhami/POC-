import { API_BASE_URL } from './config';

export interface ApiError extends Error {
  status: number;
  details?: unknown;
}

interface RequestOptions extends RequestInit {
  token?: string;
}

export async function apiRequest<T>(path: string, options: RequestOptions = {}): Promise<T> {
  const { token, headers, body, ...rest } = options;
  const url = `${API_BASE_URL}${path}`;
  const requestHeaders = new Headers(headers);

  if (token) {
    requestHeaders.set('Authorization', `Bearer ${token}`);
  }

  const isFormData = typeof FormData !== 'undefined' && body instanceof FormData;

  if (!isFormData && body && !requestHeaders.has('Content-Type')) {
    requestHeaders.set('Content-Type', 'application/json');
  }

  const response = await fetch(url, {
    ...rest,
    body: isFormData || !body ? body : JSON.stringify(body),
    headers: requestHeaders
  });

  const text = await response.text();
  const hasBody = text.length > 0;
  let data: unknown = null;

  if (hasBody) {
    try {
      data = JSON.parse(text);
    } catch (error) {
      data = text;
    }
  }

  if (!response.ok) {
    const error: ApiError = Object.assign(new Error('Request failed'), {
      status: response.status,
      details: data
    });
    throw error;
  }

  return data as T;
}

export async function uploadFormData<T>(path: string, formData: FormData, token?: string): Promise<T> {
  return apiRequest<T>(path, {
    method: 'POST',
    body: formData,
    token
  });
}
