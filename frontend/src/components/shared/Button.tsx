import { ButtonHTMLAttributes, PropsWithChildren } from 'react';
import clsx from 'clsx';
import './Button.css';

type ButtonVariant = 'primary' | 'secondary' | 'ghost';

interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: ButtonVariant;
  fullWidth?: boolean;
}

function Button({ variant = 'primary', fullWidth, children, className, ...rest }: PropsWithChildren<ButtonProps>) {
  return (
    <button
      className={clsx('button', `button--${variant}`, fullWidth && 'button--full-width', className)}
      {...rest}
    >
      {children}
    </button>
  );
}

export default Button;
