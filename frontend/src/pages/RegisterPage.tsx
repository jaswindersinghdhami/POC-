import AuthCard from '../components/auth/AuthCard';
import RegisterForm from '../components/auth/RegisterForm';
import './AuthPage.css';

function RegisterPage() {
  return (
    <main className="auth-page">
      <AuthCard
        title="Create an account"
        subtitle="Collaborate in real-time with your teammates"
      >
        <RegisterForm />
      </AuthCard>
    </main>
  );
}

export default RegisterPage;
