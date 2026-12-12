// Shared wording helpers for notices, so every push and screen names things the same way.

/** Request reference as the app shows it: SPG- + first 5 characters (e.g. SPG-2D205). */
export const requestRef = (id: string) => `SPG-${(id ?? '').slice(0, 5).toUpperCase()}`;

/** A store by its company name, anyone else by full name. */
export const displayName = (u?: { companyName?: string | null; fullName?: string | null } | null) =>
  u?.companyName?.trim() || u?.fullName?.trim() || 'مستخدم سبورجو';
