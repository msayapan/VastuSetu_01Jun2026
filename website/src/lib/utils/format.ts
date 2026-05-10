/**
 * India-context formatters. Currency uses ₹ and the Indian numbering system
 * (lakh / crore via Intl 'en-IN').
 */

const INR_FORMATTER = new Intl.NumberFormat('en-IN', {
  style: 'currency',
  currency: 'INR',
  maximumFractionDigits: 0,
});

const COMPACT_INR = new Intl.NumberFormat('en-IN', {
  notation: 'compact',
  maximumFractionDigits: 2,
});

/** Formats a rupee amount as `₹85,00,000`. */
export function formatINR(amount: number | null | undefined): string {
  if (amount == null || Number.isNaN(amount)) return '—';
  return INR_FORMATTER.format(amount);
}

/** Formats a rupee amount as `₹85L` or `₹2.4Cr`. */
export function formatINRCompact(amount: number | null | undefined): string {
  if (amount == null || Number.isNaN(amount)) return '—';
  if (amount >= 1_00_00_000) {
    const cr = amount / 1_00_00_000;
    return `₹${cr.toFixed(cr >= 10 ? 1 : 2)} Cr`;
  }
  if (amount >= 1_00_000) {
    const l = amount / 1_00_000;
    return `₹${l.toFixed(l >= 10 ? 0 : 1)} L`;
  }
  return `₹${COMPACT_INR.format(amount)}`;
}

const DATE_FORMATTER = new Intl.DateTimeFormat('en-IN', {
  day: '2-digit',
  month: 'short',
  year: 'numeric',
});

export function formatDate(input: string | number | Date | null | undefined): string {
  if (!input) return '—';
  const d = typeof input === 'string' || typeof input === 'number' ? new Date(input) : input;
  if (Number.isNaN(d.getTime())) return '—';
  return DATE_FORMATTER.format(d);
}

export function formatArea(sqft: number | null | undefined): string {
  if (sqft == null) return '—';
  return `${Math.round(sqft).toLocaleString('en-IN')} sq ft`;
}

const RELATIVE_FORMATTER = new Intl.RelativeTimeFormat('en-IN', { numeric: 'auto' });

export function formatRelative(input: string | Date): string {
  const d = typeof input === 'string' ? new Date(input) : input;
  const diffMs = d.getTime() - Date.now();
  const diffSec = Math.round(diffMs / 1000);
  const abs = Math.abs(diffSec);
  if (abs < 60) return RELATIVE_FORMATTER.format(diffSec, 'second');
  if (abs < 3600) return RELATIVE_FORMATTER.format(Math.round(diffSec / 60), 'minute');
  if (abs < 86_400) return RELATIVE_FORMATTER.format(Math.round(diffSec / 3600), 'hour');
  return RELATIVE_FORMATTER.format(Math.round(diffSec / 86_400), 'day');
}

export function maskEmail(email: string): string {
  const at = email.indexOf('@');
  if (at <= 1) return email;
  const local = email.slice(0, at);
  const domain = email.slice(at);
  if (local.length <= 2) return email;
  return `${local[0]}***${local[local.length - 1]}${domain}`;
}

export function maskPhone(phone: string): string {
  if (phone.length < 4) return phone;
  return `***${phone.slice(-4)}`;
}
