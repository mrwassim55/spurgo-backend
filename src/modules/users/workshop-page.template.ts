export interface PublicWorkshopView {
  id: string;
  companyName: string;
  fullName: string;
  specializations: string;
  region: string;
  city: string;
  address: string;
  latitude: number | null;
  longitude: number | null;
  phoneNumber: string;
  whatsapp: string;
  verificationStatus: string;
}

const escapeHtml = (value: string): string =>
  String(value || '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');

export function renderWorkshopPublicPage(w: PublicWorkshopView): string {
  const title = escapeHtml(w.companyName || w.fullName);
  const specs = (w.specializations || '')
    .split(',')
    .map((s) => s.trim())
    .filter(Boolean);
  const locationText = [w.address, w.city, w.region].filter(Boolean).join(' • ');
  const mapUrl =
    w.latitude != null && w.longitude != null
      ? `https://www.google.com/maps/search/?api=1&query=${w.latitude},${w.longitude}`
      : '';
  const waDigits = (w.whatsapp || w.phoneNumber || '').replace(/[^\d]/g, '');
  const waUrl = waDigits ? `https://wa.me/${waDigits}` : '';

  return `<!doctype html>
<html lang="ar" dir="rtl">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>${title} | Spurgo</title>
  <link href="https://fonts.googleapis.com/css2?family=Cairo:wght@400;600;700;800&display=swap" rel="stylesheet" />
  <style>
    * { box-sizing: border-box; font-family: 'Cairo', sans-serif; }
    body { margin: 0; background: #f8fafc; color: #0f172a; padding: 20px 14px 40px; }
    .wrap { max-width: 560px; margin: 0 auto; display: flex; flex-direction: column; gap: 14px; }
    .card { background: #fff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 18px; }
    .brand { display: flex; align-items: center; justify-content: space-between; margin-bottom: 10px; }
    .badge { background: #fff7ed; color: #ff7a00; border: 1px solid #ffedd5; font-size: 12px; font-weight: 700; padding: 4px 10px; border-radius: 6px; }
    h1 { margin: 0 0 4px; font-size: 22px; font-weight: 800; }
    .muted { color: #64748b; font-size: 13px; margin: 0; }
    .chips { display: flex; flex-wrap: wrap; gap: 8px; margin-top: 10px; }
    .chip { background: #fff7ed; border: 1px solid #fed7aa; color: #c2410c; padding: 5px 10px; border-radius: 6px; font-size: 12px; font-weight: 700; }
    .actions { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; margin-top: 12px; }
    .btn { display: inline-flex; align-items: center; justify-content: center; text-decoration: none; padding: 11px 14px; border-radius: 8px; font-weight: 700; font-size: 14px; cursor: pointer; border: none; }
    .btn-primary { background: #ff7a00; color: #fff; }
    .btn-dark { background: #0f172a; color: #fff; }
    .btn-green { background: #16a34a; color: #fff; }
    .btn-outline { background: #f8fafc; color: #0f172a; border: 1px solid #cbd5e1; width: 100%; margin-top: 10px; }
    label { display: block; font-size: 13px; font-weight: 700; margin: 10px 0 4px; }
    input, textarea { width: 100%; padding: 10px 12px; border: 1px solid #cbd5e1; border-radius: 8px; font-size: 14px; background: #f8fafc; }
    .status { margin-top: 10px; font-size: 13px; font-weight: 700; }
  </style>
</head>
<body>
  <div class="wrap">
    <div class="card">
      <div class="brand">
        <span class="badge">ورشة صيانة معتمدة • Spurgo</span>
        ${w.verificationStatus === 'approved' ? '<span class="badge" style="background:#f0fdf4;color:#16a34a;border-color:#bbf7d0;">موثق ✓</span>' : ''}
      </div>
      <h1>${title}</h1>
      <p class="muted">${escapeHtml(w.fullName)}</p>
    </div>

    <div class="card">
      <strong>التخصصات</strong>
      <div class="chips">
        ${specs.length ? specs.map((s) => `<span class="chip">${escapeHtml(s)}</span>`).join('') : '<span class="muted">صيانة عامة</span>'}
      </div>
    </div>

    <div class="card">
      <strong>الموقع ومعلومات التواصل</strong>
      <p class="muted" style="margin-top:6px;">${locationText ? escapeHtml(locationText) : 'غير محدد'}</p>
      <div class="actions">
        ${w.phoneNumber ? `<a class="btn btn-primary" href="tel:${escapeHtml(w.phoneNumber)}">اتصال: ${escapeHtml(w.phoneNumber)}</a>` : ''}
        ${waUrl ? `<a class="btn btn-green" href="${waUrl}" target="_blank">واتساب</a>` : ''}
      </div>
      ${mapUrl ? `<a class="btn btn-outline" href="${mapUrl}" target="_blank">فتح موقع الورشة في خرائط جوجل 📍</a>` : ''}
    </div>

    <div class="card">
      <strong>أرسل رسالة إلى الورشة</strong>
      <form id="msgForm">
        <label>الاسم</label>
        <input name="senderName" required placeholder="أدخل اسمك" />
        <label>رقم الهاتف (اختياري)</label>
        <input name="senderPhone" placeholder="0912345678" />
        <label>الرسالة</label>
        <textarea name="message" rows="3" required placeholder="اكتب استفسارك أو تفاصيل العطل..."></textarea>
        <button class="btn btn-dark" style="width:100%;margin-top:12px;" type="submit">إرسال الرسالة</button>
        <div id="status" class="status"></div>
      </form>
    </div>
  </div>
  <script>
    document.getElementById('msgForm').addEventListener('submit', async (e) => {
      e.preventDefault();
      const status = document.getElementById('status');
      status.textContent = 'جاري الإرسال...';
      const fd = new FormData(e.target);
      try {
        const res = await fetch('/api/users/workshop/${escapeHtml(w.id)}/messages', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify(Object.fromEntries(fd.entries()))
        });
        if (!res.ok) throw new Error();
        e.target.reset();
        status.style.color = '#16a34a';
        status.textContent = 'تم إرسال رسالتك إلى الورشة بنجاح ✓';
      } catch {
        status.style.color = '#dc2626';
        status.textContent = 'تعذر إرسال الرسالة، حاول مرة أخرى.';
      }
    });
  </script>
</body>
</html>`;
}
