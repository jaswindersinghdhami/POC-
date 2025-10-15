import { PropsWithChildren } from 'react';
import './AuthCard.css';

interface AuthCardProps extends PropsWithChildren {
  title: string;
  subtitle?: string;
}

function AuthCard({ title, subtitle, children }: AuthCardProps) {
  return (
    <div className="auth-card">
      <header className="auth-card__header">
        <h1>{title}</h1>
        {subtitle ? <p>{subtitle}</p> : null}
      </header>
      <div className="auth-card__body">{children}</div>
    </div>
  );
}

export default AuthCard;
