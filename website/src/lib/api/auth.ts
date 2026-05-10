import { apiClient } from './client';
import type { LoginRequest, LoginResponse } from '@/types/user';

const AUTH_GATEWAY_PREFIX = '/auth';

export const authApi = {
  /** POST /auth/login — public endpoint. */
  login: (payload: LoginRequest) =>
    apiClient.post<LoginResponse>(`${AUTH_GATEWAY_PREFIX}/login`, payload, {
      anonymous: true,
    }),

  /** POST /auth/refresh-token — accepts refreshToken in body. */
  refresh: (refreshToken: string) =>
    apiClient.post<LoginResponse>(
      `${AUTH_GATEWAY_PREFIX}/refresh-token`,
      { refreshToken },
      { anonymous: true },
    ),

  /** POST /auth/logout — invalidates current token. */
  logout: () => apiClient.post<void>(`${AUTH_GATEWAY_PREFIX}/logout`),
};
