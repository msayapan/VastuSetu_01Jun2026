import { cn } from '@/lib/utils/cn';
import type { HTMLAttributes } from 'react';

export function Card({ className, ...rest }: HTMLAttributes<HTMLDivElement>) {
  return (
    <div
      className={cn(
        'rounded-2xl border border-canvas-border bg-canvas-raised p-6 shadow-soft',
        className,
      )}
      {...rest}
    />
  );
}
