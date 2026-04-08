import { useEffect, useState } from 'react'
import './App.css'

function App() {
  const [message, setMessage] = useState('loading...')

  useEffect(() => {
    fetch('/api/health')
      .then((res) => res.json())
      .then((data) => setMessage(data.message))
      .catch(() => setMessage('error'))
  }, [])

  return (
    <>
      <h1>Hello Frontend</h1>
      <div className="card">
        <p>Backend health: {message}</p>
      </div>
    </>
  )
}

export default App
