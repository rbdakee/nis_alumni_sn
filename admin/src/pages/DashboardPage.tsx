import { useEffect, useState } from 'react';
import { Row, Col, Card, Statistic, Spin } from 'antd';
import {
  UserOutlined,
  CheckCircleOutlined,
  FileTextOutlined,
  DollarOutlined,
  FundOutlined,
  MessageOutlined,
} from '@ant-design/icons';
import type { DashboardStats } from '../types';
import { getStats } from '../api/endpoints';

export default function DashboardPage() {
  const [stats, setStats] = useState<DashboardStats | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    getStats().then((r) => setStats(r.data)).finally(() => setLoading(false));
  }, []);

  if (loading) return <Spin size="large" style={{ display: 'block', marginTop: 100 }} />;
  if (!stats) return null;

  const items = [
    { title: 'Всего пользователей', value: stats.total_users, icon: <UserOutlined />, color: '#6DBF25' },
    { title: 'Активных', value: stats.active_users, icon: <CheckCircleOutlined />, color: '#52c41a' },
    { title: 'Постов', value: stats.total_posts, icon: <FileTextOutlined />, color: '#1890ff' },
    { title: 'Сумма донатов (тг)', value: stats.total_donations_amount, icon: <DollarOutlined />, color: '#E8882D' },
    { title: 'Кампаний активных', value: stats.active_campaigns, icon: <FundOutlined />, color: '#895B3B' },
    { title: 'Контактов на рассмотрении', value: stats.contacts_pending, icon: <MessageOutlined />, color: '#faad14' },
  ];

  return (
    <>
      <h2>Дашборд</h2>
      <Row gutter={[16, 16]}>
        {items.map((item) => (
          <Col xs={24} sm={12} lg={8} key={item.title}>
            <Card>
              <Statistic title={item.title} value={item.value} prefix={item.icon} valueStyle={{ color: item.color }} />
            </Card>
          </Col>
        ))}
      </Row>
    </>
  );
}
