// Digits-only international form. Local Libyan input (091…, 91…, 00218…, +218 091…, Arabic digits) becomes 2189XXXXXXXX;
// other countries' numbers are passed through unchanged.
export function toMsisdn(phone?: string): string {
  const digits = (phone || '')
    .replace(/[٠-٩]/g, (d) => String(d.charCodeAt(0) - 0x0660))
    .replace(/\D/g, '')
    .replace(/^00/, '');
  if (digits.startsWith('2180')) return '218' + digits.slice(4);
  if (digits.startsWith('0')) return '218' + digits.slice(1);
  if (/^9\d{8}$/.test(digits)) return '218' + digits;
  return digits;
}
