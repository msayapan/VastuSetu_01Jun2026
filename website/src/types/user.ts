/**
 * User-related types. Mirrors backend/vs-user-gateway/src/main/resources/api-spec/openapi.yaml
 * (User, UserType, UserStatus, KycStatusEnum) and dto/UserResponse.java.
 */

export type UserType = 'BUYER' | 'SELLER' | 'AGENT' | 'BUILDER' | 'ADMIN';

export type UserStatus = 'ACTIVE' | 'BANNED' | 'SUSPENDED' | 'PENDING_VERIFICATION';

export type KycStatus =
  | 'NOT_SUBMITTED'
  | 'PENDING'
  | 'VERIFIED'
  | 'REJECTED'
  | 'EXPIRED';

export interface User {
  userId: string;
  email: string;
  phone: string;
  firstName?: string;
  lastName?: string;
  fullName?: string;
  bio?: string;
  avatarUrl?: string;
  userType: UserType;
  kycStatus?: KycStatus;
  status: UserStatus;
  emailVerified?: boolean;
  phoneVerified?: boolean;
  referralCode?: string;
  createdAt: string;
  updatedAt?: string;
}

export interface UserRegistrationRequest {
  email: string;
  phone: string;
  password: string;
  firstName?: string;
  lastName?: string;
  userType?: UserType;
}

export interface LoginRequest {
  identifier: string; // email or phone (E.164)
  password: string;
  deviceId?: string;
}

export interface LoginResponse {
  accessToken: string;
  refreshToken: string;
  tokenType: string;
  expiresIn: number;
  refreshExpiresIn?: number;
  userId: string;
  riskScore?: number;
}

export interface AuthSnapshot {
  accessToken: string;
  userId: string;
  expiresAt: number; // epoch ms
}
