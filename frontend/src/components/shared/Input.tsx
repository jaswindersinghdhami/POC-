import { forwardRef, InputHTMLAttributes } from 'react';
import './Input.css';

interface InputProps extends InputHTMLAttributes<HTMLInputElement> {
  label?: string;
  error?: string | null;
}

const Input = forwardRef<HTMLInputElement, InputProps>(function Input(
  { label, error, id, ...rest },
  ref
) {
  return (
    <label className="input__wrapper">
      {label ? (
        <span className="input__label" htmlFor={id}>
          {label}
        </span>
      ) : null}
      <input ref={ref} id={id} className="input__control" {...rest} />
      {error ? <span className="input__error">{error}</span> : null}
    </label>
  );
});

export default Input;
