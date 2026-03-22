import client from './client';
import type {
  User,
  Post,
  DonationCampaign,
  Donation,
  ContactRequest,
  DashboardStats,
  ImportResult,
  PaginatedResponse,
} from '../types';

// Auth
export const login = (iin: string, password: string) =>
  client.post<{ access_token: string; refresh_token: string; must_change_password: boolean }>(
    '/auth/login',
    { iin, password },
  );

// Dashboard
export const getStats = () =>
  client.get<DashboardStats>('/admin/stats');

// Users
export const getUsers = (params: { skip?: number; limit?: number; q?: string; graduation_year?: number; is_active?: boolean }) =>
  client.get<PaginatedResponse<User>>('/admin/users', { params });

export const getUser = (id: number) =>
  client.get<User>(`/admin/users/${id}`);

export const updateUser = (id: number, data: Partial<User>) =>
  client.patch<User>(`/admin/users/${id}`, data);

export const createUser = (data: Partial<User>) =>
  client.post<User>('/admin/users', data);

export const deleteUser = (id: number) =>
  client.delete(`/admin/users/${id}`);

// Import
export const importCsv = (file: File) => {
  const formData = new FormData();
  formData.append('file', file);
  return client.post<ImportResult>('/admin/import-csv', formData, {
    headers: { 'Content-Type': 'multipart/form-data' },
  });
};

// Posts
export const getPosts = (params: { skip?: number; limit?: number }) =>
  client.get<PaginatedResponse<Post>>('/admin/posts', { params });

export const deletePost = (id: number) =>
  client.delete(`/admin/posts/${id}`);

// Campaigns
export const getCampaigns = (params: { skip?: number; limit?: number }) =>
  client.get<PaginatedResponse<DonationCampaign>>('/admin/campaigns', { params });

export const updateCampaign = (id: number, data: { status?: string; title?: string; description?: string; goal_amount?: number }) =>
  client.patch(`/admin/campaigns/${id}`, data);

export const addCampaignReport = (id: number, data: { title: string; amount: number; description?: string; receipt_url?: string }) =>
  client.post(`/admin/campaigns/${id}/reports`, data);

// Donations
export const getDonations = (params: { skip?: number; limit?: number }) =>
  client.get<PaginatedResponse<Donation>>('/admin/donations', { params });

export const updateDonation = (id: number, data: { status: string }) =>
  client.patch(`/admin/donations/${id}`, data);

// Contacts
export const getContacts = (params: { skip?: number; limit?: number }) =>
  client.get<PaginatedResponse<ContactRequest>>('/admin/contacts', { params });
