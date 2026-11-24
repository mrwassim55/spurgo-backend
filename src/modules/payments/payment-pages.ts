const esc = (v: unknown) =>
  String(v ?? '').replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);

const RESULT = {
  success: { icon: '✓', bg: '#ECFDF5', fg: '#059669', title: 'تم الدفع بنجاح!' },
  pending: { icon: '…', bg: '#FFF7ED', fg: '#EA580C', title: 'الدفع قيد التأكيد' },
  failed: { icon: '✕', bg: '#FEF2F2', fg: '#DC2626', title: 'لم تكتمل عملية الدفع' },
} as const;

// Shown in the browser after paying; returns to the app through the spurgo:// link.
export function resultPage(status: keyof typeof RESULT, text: string, customRef?: string): string {
  const r = RESULT[status];
  const link = `spurgo://payment-result?ref=${encodeURIComponent(customRef || '')}&status=${status}`;
  return `<!DOCTYPE html>
<html dir="rtl" lang="ar">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>${r.title}</title>
  <link href="https://fonts.googleapis.com/css2?family=Cairo:wght@600;700;800&display=swap" rel="stylesheet">
  <style>
    body { font-family: 'Cairo', sans-serif; background: #F8FAFC; display: flex; align-items: center; justify-content: center; min-height: 100vh; margin: 0; padding: 20px; box-sizing: border-box; }
    .card { background: white; border-radius: 10px; padding: 36px 24px; max-width: 420px; width: 100%; text-align: center; border: 1px solid #E2E8F0; }
    .icon { width: 72px; height: 72px; background: ${r.bg}; color: ${r.fg}; border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto 18px; font-size: 34px; font-weight: bold; }
    h2 { color: #0F172A; margin: 0 0 8px; font-size: 22px; }
    p { color: #475569; font-size: 14px; margin: 0 0 20px; line-height: 1.6; }
    .ref { background: #F1F5F9; border-radius: 6px; padding: 8px; font-family: monospace; font-size: 13px; margin-bottom: 24px; direction: ltr; }
    .btn { display: inline-block; background: #009E60; color: white; padding: 13px 28px; border-radius: 6px; text-decoration: none; font-weight: 800; }
  </style>
</head>
<body>
  <div class="card">
    <div class="icon">${r.icon}</div>
    <h2>${r.title}</h2>
    <p>${esc(text)}</p>
    ${customRef ? `<div class="ref">${esc(customRef)}</div><a href="${esc(link)}" class="btn">العودة لتطبيق سبورجو</a>` : ''}
  </div>
  ${status === 'success' ? `<script>setTimeout(function () { window.location.href = ${JSON.stringify(link)}; }, 1500);</script>` : ''}
</body>
</html>`;
}

// Sandbox only: stands in for the gateway's page while testing.
export function sandboxCheckoutPage(tx: { customRef: string; amount: number }, phone: string): string {
  return `<!DOCTYPE html>
<html dir="rtl" lang="ar">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>بوابة الدفع الإلكتروني | إدفع لي (Edfaly)</title>
  <link href="https://fonts.googleapis.com/css2?family=Cairo:wght@400;600;700;800;900&display=swap" rel="stylesheet">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body { font-family: 'Cairo', sans-serif; background: #F1F5F9; color: #0F172A; display: flex; align-items: center; justify-content: center; min-height: 100vh; padding: 20px 14px; }
    .checkout-wrapper { max-width: 440px; width: 100%; background: #FFFFFF; border-radius: 10px; border: 1.5px solid #E2E8F0; box-shadow: 0 10px 25px rgba(0,0,0,0.05); overflow: hidden; }
    .header { background: linear-gradient(135deg, #007042, #009E60); padding: 22px 20px; color: white; text-align: center; }
    .header .logo-row { display: flex; align-items: center; justify-content: center; gap: 8px; margin-bottom: 6px; }
    .header .edfaly-badge { background: rgba(255,255,255,0.18); border: 1px solid rgba(255,255,255,0.3); border-radius: 6px; padding: 4px 10px; font-size: 13px; font-weight: 800; }
    .header h1 { font-size: 20px; font-weight: 800; }
    .header p { font-size: 12px; opacity: 0.9; }
    .order-box { background: #F8FAFC; border-bottom: 1px solid #E2E8F0; padding: 14px 20px; display: flex; justify-content: space-between; align-items: center; }
    .order-box .label { font-size: 13px; color: #64748B; font-weight: 600; }
    .order-box .amount { font-size: 20px; font-weight: 900; color: #009E60; }
    .body-content { padding: 20px; }
    .test-box { background: #ECFDF5; border: 1.5px dashed #059669; border-radius: 8px; padding: 14px; margin-bottom: 18px; }
    .test-box .tag { display: inline-block; background: #059669; color: white; font-size: 11px; font-weight: 800; padding: 2px 8px; border-radius: 4px; margin-bottom: 6px; }
    .test-box p { font-size: 12.5px; color: #065F46; line-height: 1.5; margin-bottom: 6px; }
    .test-box ul { list-style: none; font-size: 12px; color: #064E3B; margin-bottom: 10px; }
    .test-box ul li { margin-bottom: 3px; }
    .test-box code { background: white; padding: 1px 6px; border-radius: 4px; font-weight: bold; border: 1px solid #A7F3D0; font-family: monospace; }
    .btn-fill { width: 100%; background: #059669; color: white; border: none; border-radius: 6px; padding: 7px; font-family: 'Cairo'; font-size: 12px; font-weight: bold; cursor: pointer; }
    .form-group { margin-bottom: 14px; }
    .form-group label { display: block; font-size: 12.5px; font-weight: 700; color: #334155; margin-bottom: 5px; }
    .form-group input { width: 100%; padding: 11px 12px; border: 1.5px solid #CBD5E1; border-radius: 6px; font-family: 'Cairo', sans-serif; font-size: 14px; outline: none; transition: border-color 0.2s; }
    .form-group input:focus { border-color: #009E60; }
    .ref-badge { font-family: monospace; font-size: 11.5px; color: #64748B; background: #F1F5F9; padding: 3px 8px; border-radius: 4px; }
    .btn-submit { width: 100%; background: #009E60; color: white; border: none; border-radius: 6px; padding: 13px; font-family: 'Cairo'; font-size: 15px; font-weight: 800; cursor: pointer; box-shadow: 0 4px 12px rgba(0, 158, 96, 0.25); transition: background 0.2s; }
    .btn-submit:hover { background: #008752; }
    .cancel-link { display: block; text-align: center; margin-top: 14px; color: #64748B; font-size: 12.5px; text-decoration: none; font-weight: 600; }
    .footer-secure { margin-top: 16px; text-align: center; font-size: 11.5px; color: #94A3B8; }
  </style>
</head>
<body>
  <div class="checkout-wrapper">
    <div class="header">
      <div class="logo-row">
        <span class="edfaly-badge">إدفع لي | Edfaly</span>
      </div>
      <h1>صفحة دفع تجريبية</h1>
      <p>لأغراض الاختبار فقط، لا يتم خصم أي مبلغ</p>
    </div>

    <div class="order-box">
      <div>
        <div class="label">قيمة المعاملة</div>
        <div class="ref-badge">${esc(tx.customRef)}</div>
      </div>
      <div class="amount">${Number(tx.amount).toFixed(2)} د.ل</div>
    </div>

    <div class="body-content">
      <div class="test-box">
        <span class="tag">بيئة الاختبار التجريبية (Sandbox)</span>
        <p>بيانات بطاقة اختبار خدمة <strong>إدفع لي</strong>:</p>
        <ul>
          <li>• رقم الهاتف: <code>091-1234567</code></li>
          <li>• رقم الهوية الوطنية: <code>666666</code></li>
          <li>• رمز التحقق المؤقت (OTP): <code>6666</code></li>
        </ul>
        <button type="button" class="btn-fill" onclick="autoFillTest()">⚡ تعبئة بيانات بطاقة الاختبار تلقائياً</button>
      </div>

      <form action="../process" method="POST">
        <input type="hidden" name="customRef" value="${esc(tx.customRef)}">

        <div class="form-group">
          <label for="phone">رقم هاتف المشترك (Edfaly Mobile)</label>
          <input type="tel" id="phone" name="phone" value="${esc(phone)}" placeholder="091-1234567" required dir="ltr">
        </div>

        <div class="form-group">
          <label for="identityCard">رقم الهوية / الرقم الوطني (Identity Card)</label>
          <input type="text" id="identityCard" name="identityCard" value="666666" placeholder="666666" required dir="ltr">
        </div>

        <div class="form-group">
          <label for="otp">رمز التأكيد المؤقت (OTP)</label>
          <input type="password" id="otp" name="otp" value="6666" placeholder="6666" maxlength="6" required dir="ltr">
        </div>

        <button type="submit" class="btn-submit">تأكيد ودفع ${Number(tx.amount).toFixed(2)} د.ل</button>
      </form>

      <a href="spurgo://payment-result?ref=${esc(tx.customRef)}&status=cancelled" class="cancel-link">إلغاء والرجوع للتطبيق</a>

      <div class="footer-secure">
        بيئة اختبار سبورجو
      </div>
    </div>
  </div>

  <script>
    function autoFillTest() {
      document.getElementById('phone').value = '091-1234567';
      document.getElementById('identityCard').value = '666666';
      document.getElementById('otp').value = '6666';
    }
  </script>
</body>
</html>`;
}
