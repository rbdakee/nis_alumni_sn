import { useEffect, useState, useCallback } from 'react';
import { Table, Tag, Popconfirm, Button, message } from 'antd';
import { DeleteOutlined } from '@ant-design/icons';
import type { Post } from '../types';
import { getPosts, deletePost } from '../api/endpoints';

export default function PostsPage() {
  const [data, setData] = useState<Post[]>([]);
  const [total, setTotal] = useState(0);
  const [loading, setLoading] = useState(false);
  const [page, setPage] = useState(1);
  const limit = 20;

  const load = useCallback(() => {
    setLoading(true);
    getPosts({ skip: (page - 1) * limit, limit })
      .then((r) => { setData(r.data.items); setTotal(r.data.total); })
      .finally(() => setLoading(false));
  }, [page]);

  useEffect(() => { load(); }, [load]);

  const handleDelete = async (id: number) => {
    await deletePost(id);
    message.success('Пост удален');
    load();
  };

  const columns = [
    { title: 'ID', dataIndex: 'id', width: 60 },
    { title: 'Автор', render: (_: unknown, r: Post) => r.user ? `${r.user.last_name} ${r.user.first_name}` : `#${r.user_id}` },
    { title: 'Текст', dataIndex: 'content', render: (v: string) => v.length > 100 ? v.slice(0, 100) + '...' : v },
    { title: 'Scope', dataIndex: 'scope', width: 100, render: (v: string) => <Tag color={v === 'network' ? 'blue' : 'green'}>{v}</Tag> },
    { title: 'Дата', dataIndex: 'created_at', width: 180, render: (v: string) => new Date(v).toLocaleString('ru-RU') },
    {
      title: 'Действия', width: 80,
      render: (_: unknown, r: Post) => (
        <Popconfirm title="Удалить пост?" onConfirm={() => handleDelete(r.id)}>
          <Button size="small" danger icon={<DeleteOutlined />} />
        </Popconfirm>
      ),
    },
  ];

  return (
    <>
      <h2>Посты</h2>
      <Table
        rowKey="id"
        columns={columns}
        dataSource={data}
        loading={loading}
        pagination={{ current: page, total, pageSize: limit, onChange: setPage, showSizeChanger: false }}
      />
    </>
  );
}
