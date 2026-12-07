import { useId, useRef, useState } from 'react'
import { formatGreeting, NAME_MAX_LENGTH } from './greeting.ts'

function Greeter() {
  const [name, setName] = useState('')
  const inputId = useId()
  const inputRef = useRef<HTMLInputElement>(null)
  const isEmpty = name.trim() === ''

  function handleClear() {
    setName('')
    inputRef.current?.focus()
  }

  return (
    <div className="greeter">
      <label htmlFor={inputId}>Your name</label>
      <input
        ref={inputRef}
        id={inputId}
        type="text"
        value={name}
        onChange={(event) => setName(event.target.value)}
        maxLength={NAME_MAX_LENGTH}
        placeholder="Type your name"
        autoComplete="off"
      />
      <button type="button" onClick={handleClear} disabled={isEmpty}>
        Clear
      </button>
      <p className="greeting" role="status">
        {formatGreeting(name)}
      </p>
    </div>
  )
}

export default Greeter
