export interface User {
  id: number;
  iin: string;
  first_name: string;
  last_name: string;
  middle_name?: string;
  graduation_year: number;
  class_letter?: string;
  school_id?: number;
  email?: string;
  phone?: string;
  whatsapp?: string;
  avatar_url?: string;
  current_city?: string;
  current_country?: string;
  bio?: string;
  salary_range_min?: number;
  salary_range_max?: number;
  linkedin_url?: string;
  telegram?: string;
  instagram?: string;
  role: 'alumni' | 'admin';
  is_active: boolean;
  created_at: string;
  updated_at: string;
}

export interface Post {
  id: number;
  user_id: number;
  user?: User;
  content: string;
  image_url?: string;
  scope: 'school' | 'network';
  created_at: string;
}

export interface DonationCampaign {
  id: number;
  type: 'school' | 'startup' | 'project';
  author_id?: number;
  author?: User;
  school_id?: number;
  title: string;
  description: string;
  goal_amount: number;
  collected_amount: number;
  kaspi_qr_url?: string;
  bank_requisites?: string;
  status: 'pending' | 'active' | 'completed' | 'rejected';
  created_at: string;
}

export interface Donation {
  id: number;
  user_id: number;
  user?: User;
  campaign_id: number;
  campaign?: DonationCampaign;
  amount: number;
  receipt_url?: string;
  status: 'pending' | 'confirmed' | 'rejected';
  created_at: string;
}

export interface ContactRequest {
  id: number;
  from_user_id: number;
  from_user?: User;
  to_user_id?: number;
  to_user?: User;
  to_school_id?: number;
  category: 'career' | 'project' | 'mentoring' | 'school' | 'investment' | 'other';
  subject: string;
  message: string;
  status: 'pending' | 'accepted' | 'declined';
  created_at: string;
}

export interface DashboardStats {
  total_users: number;
  active_users: number;
  total_posts: number;
  total_donations_amount: number;
  total_campaigns: number;
  active_campaigns: number;
  contacts_pending: number;
}

export interface ImportResult {
  created: number;
  skipped: number;
  errors: string[];
  credentials?: string;
}

export interface PaginatedResponse<T> {
  items: T[];
  total: number;
  offset: number;
  limit: number;
}
