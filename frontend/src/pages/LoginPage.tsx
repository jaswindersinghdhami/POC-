import AuthCard from '../components/auth/AuthCard';
import LoginForm from '../components/auth/LoginForm';
import './AuthPage.css';

function LoginPage() {
  return (
    <main className="auth-page">
      <AuthCard title="Welcome back" subtitle="Sign in to continue the conversation">
        <LoginForm />
      </AuthCard>
    </main>
  );
}

export default LoginPage;
