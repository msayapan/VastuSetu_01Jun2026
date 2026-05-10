import { ShieldCheck, ShieldAlert, ShieldQuestion } from 'lucide-react';
import { Badge } from '@/components/ui/Badge';
import type { Property } from '@/types/property';

export function RERABadge({ rera }: { rera: Property['rera'] }) {
  if (!rera) return null;

  if (rera.status === 'REGISTERED') {
    return (
      <Badge tone="success" className="gap-1">
        <ShieldCheck className="h-3 w-3" />
        RERA Verified
      </Badge>
    );
  }
  if (rera.status === 'NOT_REGISTERED') {
    return (
      <Badge tone="neutral" className="gap-1">
        <ShieldQuestion className="h-3 w-3" />
        Not RERA-required
      </Badge>
    );
  }
  return (
    <Badge tone="warning" className="gap-1">
      <ShieldAlert className="h-3 w-3" />
      RERA: {rera.status}
    </Badge>
  );
}
