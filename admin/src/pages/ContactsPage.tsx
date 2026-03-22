import { useEffect, useState, useCallback } from 'react';
import { Table, Tag } from 'antd';
import type { ContactRequest } from '../types';
import { getContacts } from '../api/endpoints';

const categoryLabels: Record<string, { label: string; color: string }> = {
  career: { label: 'Карьера', color: 'blue' },
  project: { label: 'Проект', color: 'purple' },
  mentoring: { label: 'Менторство', color: 'cyan' },
  school: { label: 'Школа', color: 'green' },
  investment: { label: 'Инвестиции', color: 'gold' },
  other: { label: 'Другое', color: 'default' },
};

const statusColors: Record<string, string> = { pending: 'orange', accepted: 'green', declined: 'red' };

export default function ContactsPage() {
  const [data, setData] = useState<ContactRequest[]>([]);
  const [total, setTotal] = useState(0);
  const [loading, setLoading] = useState(false);
  const [page, setPage] = useState(1);
  const limit = 20;

  const load = useCallback(() => {
    setLoading(true);
    getContacts({ skip: (page - 1) * limit, limit })
      .then((r) => { setData(r.data.items); setTotal(r.data.total); })
      .finally(() => setLoading(false));
  }, [page]);

  useEffect(() => { load(); }, [load]);

  const columns = [
    { title: 'ID', dataIndex: 'id', width: 60 },
    { title: 'От кого', render: (_: unknown, r: ContactRequest) => r.from_user ? `${r.from_user.last_name} ${r.from_user.first_name}` : `#${r.from_user_id}` },
    { title: 'Категория', dataIndex: 'category', width: 130, render: (v: string) => { const c = categoryLabels[v]; return <Tag color={c?.color}>{c?.label || v}</Tag>; } },
    { title: 'Тема', dataIndex: 'subject' },
    { title: 'Сообщение', dataIndex: 'message', render: (v: string) => v.length > 80 ? v.slice(0, 80) + '...' : v },
    { title: 'Статус', dataIndex: 'status', width: 110, render: (v: string) => <Tag color={statusColors[v]}>{v}</Tag> },
    { title: 'Дата', dataIndex: 'created_at', width: 180, render: (v: string) => new Date(v).toLocaleString('ru-RU') },
  ];

  return (
    <>
      <h2>Контакты</h2>
      <Table rowKey="id" columns={columns} dataSource={data} loading={loading}
        pagination={{ current: page, total, pageSize: limit, onChange: setPage, showSizeChanger: false }} />
    </>
  );
}
