import { Star } from 'lucide-react';
import { cn } from '@/lib/utils/cn';

export function StarRating({
  value,
  size = 14,
  showNumber = true,
}: {
  value?: number;
  size?: number;
  showNumber?: boolean;
}) {
  if (value == null) return null;
  const filled = Math.round(value);
  return (
    <span className="inline-flex items-center gap-1 text-ink-soft">
      <span className="inline-flex" aria-label={`${value.toFixed(1)} out of 5`}>
        {Array.from({ length: 5 }).map((_, i) => (
          <Star
            key={i}
            width={size}
            height={size}
            className={cn(
              'stroke-[1.5]',
              i < filled ? 'fill-accent-500 text-accent-500' : 'text-canvas-border',
            )}
          />
        ))}
      </span>
      {showNumber && <span className="text-xs font-medium">{value.toFixed(1)}</span>}
    </span>
  );
}
