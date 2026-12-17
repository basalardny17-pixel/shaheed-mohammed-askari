import React, { useEffect, useMemo, useState } from 'react';
import { createRoot } from 'react-dom/client';
import { createClient } from '@supabase/supabase-js';
import './style.css';

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL;
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY;
const supabase = supabaseUrl && supabaseAnonKey ? createClient(supabaseUrl, supabaseAnonKey) : null;

const sections = [
  { key: 'news', label: 'الإعلام والأخبار', fields: ['title', 'body'], columns: ['title', 'published', 'created_at'] },
  { key: 'majalis', label: 'المجالس الحسينية', fields: ['title', 'description', 'location'], columns: ['title', 'location', 'published'] },
  { key: 'media_items', label: 'الصور الميدانية', fields: ['title', 'description', 'album'], columns: ['title', 'album', 'published'] },
  { key: 'library_items', label: 'المكتبة الصورية', fields: ['title', 'description', 'file_type'], columns: ['title', 'file_type', 'published'] },
];

function App() {
  const [session, setSession] = useState(null);
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [active, setActive] = useState('news');
  const [items, setItems] = useState([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [notice, setNotice] = useState('');
  const [draft, setDraft] = useState(null);
  const [file, setFile] = useState(null);

  useEffect(() => {
    if (!supabase) return;
    supabase.auth.getSession().then(({ data }) => setSession(data.session));
    const { data: listener } = supabase.auth.onAuthStateChange((_event, next) => setSession(next));
    return () => listener.subscription.unsubscribe();
  }, []);

  const section = useMemo(() => sections.find(s => s.key === active) || sections[0], [active]);

  async function loadItems() {
    if (!supabase || !session) return;
    setLoading(true); setError('');
    const { data, error: queryError } = await supabase.from(active).select('*').order('created_at', { ascending: false }).limit(100);
    if (queryError) setError(queryError.message);
    else setItems(data || []);
    setLoading(false);
  }

  useEffect(() => { loadItems(); }, [active, session]);

  async function signIn(event) {
    event.preventDefault(); setError('');
    const { error: authError } = await supabase.auth.signInWithPassword({ email, password });
    if (authError) setError(authError.message);
  }

  async function saveItem(event) {
    event.preventDefault(); if (!draft) return;
    setLoading(true); setError(''); setNotice('');
    const payload = { ...draft };
    delete payload.id; delete payload.created_at; delete payload.updated_at;
    if (file) {
      const ext = file.name.split('.').pop();
      const path = `${active}/${crypto.randomUUID()}.${ext}`;
      const { error: uploadError } = await supabase.storage.from('procession-media').upload(path, file, { upsert: false });
      if (uploadError) { setError(uploadError.message); setLoading(false); return; }
      if (active === 'media_items' || active === 'library_items') payload.file_path = path;
      else payload.cover_path = path;
    }
    const result = draft.id
      ? await supabase.from(active).update(payload).eq('id', draft.id)
      : await supabase.from(active).insert({ ...payload, created_by: session.user.id });
    if (result.error) setError(result.error.message);
    else { setNotice('تم حفظ البيانات.'); setDraft(null); setFile(null); await loadItems(); }
    setLoading(false);
  }

  async function removeItem(id) {
    if (!window.confirm('هل تريد حذف هذا العنصر نهائياً؟')) return;
    const { error: deleteError } = await supabase.from(active).delete().eq('id', id);
    if (deleteError) setError(deleteError.message);
    else { setNotice('تم الحذف.'); await loadItems(); }
  }

  async function togglePublished(item) {
    const { error: updateError } = await supabase.from(active).update({ published: !item.published }).eq('id', item.id);
    if (updateError) setError(updateError.message); else await loadItems();
  }

  if (!supabase) return <main className="setup"><div className="brand-mark">م</div><h1>لوحة إدارة الموكب</h1><p>أضف إعدادات Supabase الخاصة بالتطبيق لتشغيل لوحة الإدارة.</p><code>VITE_SUPABASE_URL</code><code>VITE_SUPABASE_ANON_KEY</code><small>هذه اللوحة مستقلة عن الموقع الإلكتروني.</small></main>;

  if (!session) return <main className="login-wrap"><form className="login-card" onSubmit={signIn}><div className="brand-mark">م</div><p className="eyebrow">لوحة التحكم المستقلة</p><h1>موكب الشهيد محمد العسكري</h1><p className="muted">سجّل الدخول بحساب إداري مخوّل.</p><label>البريد الإلكتروني<input type="email" value={email} onChange={e => setEmail(e.target.value)} required /></label><label>كلمة المرور<input type="password" value={password} onChange={e => setPassword(e.target.value)} required /></label>{error && <p className="error">{error}</p>}<button className="primary">تسجيل الدخول</button></form></main>;

  return <div className="app-shell">
    <aside className="sidebar"><div className="side-brand"><div className="brand-mark">م</div><div><strong>إدارة الموكب</strong><small>نظام مستقل</small></div></div><nav>{sections.map(s => <button key={s.key} className={active === s.key ? 'nav-item selected' : 'nav-item'} onClick={() => { setActive(s.key); setDraft(null); }}>{s.label}</button>)}</nav><button className="logout" onClick={() => supabase.auth.signOut()}>تسجيل الخروج</button></aside>
    <main className="content"><header className="topbar"><div><p className="eyebrow">إدارة المحتوى</p><h1>{section.label}</h1></div><span className="user-pill">{session.user.email}</span></header>
      <section className="toolbar"><p>أضف المحتوى وعدّله، ثم انشره ليظهر في التطبيق.</p><button className="primary" onClick={() => { const base = Object.fromEntries(section.fields.map(f => [f, ''])); setDraft({ ...base, published: false }); setFile(null); }}>+ إضافة محتوى</button></section>
      {error && <p className="error banner">{error}</p>}{notice && <p className="success banner">{notice}</p>}
      {draft && <form className="editor" onSubmit={saveItem}><div className="editor-head"><h2>{draft.id ? 'تعديل المحتوى' : 'إضافة محتوى جديد'}</h2><button type="button" className="quiet" onClick={() => setDraft(null)}>إغلاق</button></div>{section.fields.map(field => <label key={field}>{({title:'العنوان',body:'النص',description:'الوصف',location:'المكان',album:'الألبوم',file_type:'نوع الملف'})[field] || field}{field === 'body' || field === 'description' ? <textarea value={draft[field] || ''} onChange={e => setDraft({ ...draft, [field]: e.target.value })} rows="4" /> : <input value={draft[field] || ''} onChange={e => setDraft({ ...draft, [field]: e.target.value })} required={field === 'title'} />}</label>)}<label>إرفاق صورة أو ملف<input type="file" onChange={e => setFile(e.target.files?.[0] || null)} /></label><label className="check"><input type="checkbox" checked={!!draft.published} onChange={e => setDraft({ ...draft, published: e.target.checked })} /> نشر المحتوى في التطبيق</label><div className="editor-actions"><button className="primary" disabled={loading}>{loading ? 'جارٍ الحفظ…' : 'حفظ'}</button><button type="button" className="quiet" onClick={() => setDraft(null)}>إلغاء</button></div></form>}
      <section className="table-card">{loading && <p className="muted pad">جارٍ تحميل المحتوى…</p>}{!loading && items.length === 0 && <p className="empty">لا يوجد محتوى بعد. ابدأ بإضافة أول عنصر.</p>}{items.map(item => <article className="item-row" key={item.id}><div className="item-main"><strong>{item.title || 'عنصر بدون عنوان'}</strong><small>{item.location || item.album || item.file_type || item.created_at?.slice(0,10) || ''}</small></div><span className={item.published ? 'status live' : 'status'}>{item.published ? 'منشور' : 'مسودة'}</span><div className="row-actions"><button onClick={() => { setDraft(item); setFile(null); }}>تعديل</button><button onClick={() => togglePublished(item)}>{item.published ? 'إلغاء النشر' : 'نشر'}</button><button className="danger" onClick={() => removeItem(item.id)}>حذف</button></div></article>)}</section>
      <footer>نظام إدارة مستقل لتطبيق موكب الشهيد محمد العسكري</footer>
    </main>
  </div>;
}

createRoot(document.getElementById('root')).render(<App />);
