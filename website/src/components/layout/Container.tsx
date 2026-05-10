import { cn } from '@/lib/utils/cn';
import type { HTMLAttributes } from 'react';

type ContainerProps = HTMLAttributes<HTMLDivElement> & {
  width?: 'narrow' | 'wide';
};

export function Container({
  width = 'wide',
  className,
  children,
  ...rest
}: ContainerProps) {
  return (
    <div
      className={cn(
        width === 'narrow' ? 'container-narrow' : 'container-wide',
        className,
      )}
      {...rest}
    >
      {children}
    </div>
  );
}
