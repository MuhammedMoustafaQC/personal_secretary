export interface IUser {
  id: string;
  name: string;
  email: string;
  phone: string;
  profileImage?: string;
  isActive: boolean;
  isSuspended?: boolean;
  suspensionEndDate?: string;
  suspensionCount?: number;
  createdAt: string;
  updatedAt?: string;
}

export interface LoginCredentials {
  email: string;
  password: string;
}

export interface RegisterData {
  name: string;
  email: string;
  phone: string;
  password: string;
}

export interface AuthResponse {
  message: string;
  token: string;
  user: IUser;
}
