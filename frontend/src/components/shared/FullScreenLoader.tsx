import './FullScreenLoader.css';

interface FullScreenLoaderProps {
  message?: string;
}

function FullScreenLoader({ message = 'Loading' }: FullScreenLoaderProps) {
  return (
    <div className="fullscreen-loader">
      <div className="fullscreen-loader__spinner" aria-hidden="true" />
      <p className="fullscreen-loader__message">{message}…</p>
    </div>
  );
}

export default FullScreenLoader;
