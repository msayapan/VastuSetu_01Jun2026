import { apiClient } from './client';
import type { User, UserRegistrationRequest } from '@/types/user';

const USERS_PREFIX = '/users';

export const usersApi = {
  /** POST /users/register — public. */
  register: (payload: UserRegistrationRequest) =>
    apiClient.post<User>(`${USERS_PREFIX}/register`, payload, { anonymous: true }),

  /** GET /users/{userId} */
  getById: (userId: string) => apiClient.get<User>(`${USERS_PREFIX}/${userId}`),

  /** GET /users/me — convenience endpoint resolved by JWT subject. */
  getMe: () => apiClient.get<User>(`${USERS_PREFIX}/me`),

  /** PUT /users/{userId} */
  update: (userId: string, payload: Partial<User>) =>
    apiClient.put<User>(`${USERS_PREFIX}/${userId}`, payload),
};
