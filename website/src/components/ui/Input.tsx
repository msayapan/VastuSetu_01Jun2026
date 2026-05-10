import { forwardRef, type InputHTMLAttributes, type ReactNode } from 'react';
import { cn } from '@/lib/utils/cn';

export interface InputProps extends InputHTMLAttributes<HTMLInputElement> {
  label?: string;
  hint?: string;
  error?: string;
  leftIcon?: ReactNode;
  rightSlot?: ReactNode;
}

export const Input = forwardRef<HTMLInputElement, InputProps>(
  ({ className, label, hint, error, leftIcon, rightSlot, id, ...rest }, ref) => {
    const inputId = id ?? rest.name;
    return (
      <label htmlFor={inputId} className="block">
        {label && (
          <span className="mb-1 block text-sm font-medium text-ink-soft">{label}</span>
        )}
        <span
          className={cn(
            'flex items-center gap-2 rounded-lg border bg-canvas-raised px-3 transition focus-within:border-brand-400 focus-within:ring-2 focus-within:ring-brand-200',
            error ? 'border-danger' : 'border-canvas-border',
          )}
        >
          {leftIcon && (
            <span className="text-ink-subtle" aria-hidden>
              {leftIcon}
            </span>
          )}
          <input
            ref={ref}
            id={inputId}
            className={cn(
              'h-10 w-full bg-transparent text-sm text-ink placeholder:text-ink-subtle focus:outline-none',
              className,
            )}
            aria-invalid={!!error || undefined}
            aria-describedby={error ? `${inputId}-error` : undefined}
            {...rest}
          />
          {rightSlot}
        </span>
        {error ? (
          <span id={`${inputId}-error`} className="mt-1 block text-xs text-danger">
            {error}
          </span>
        ) : hint ? (
          <span className="mt-1 block text-xs text-ink-muted">{hint}</span>
        ) : null}
      </label>
    );
  },
);

Input.displayName = 'Input';
