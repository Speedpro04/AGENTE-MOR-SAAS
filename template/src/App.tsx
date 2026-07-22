import { Routes, Route, Navigate } from 'react-router'
import { useSession } from '@/lib/useSession'

/**
 * Shell do app. Rotas públicas mínimas (login) + rotas protegidas.
 * Marketing e páginas indexáveis NÃO vivem aqui — vão para a linha-web.
 */
export default function App() {
  return (
    <Routes>
      <Route path="/login" element={<Login />} />
      <Route
        path="/*"
        element={
          <Protected>
            <Routes>
              <Route path="/" element={<Dashboard />} />
              <Route path="*" element={<Navigate to="/" replace />} />
            </Routes>
          </Protected>
        }
      />
    </Routes>
  )
}

function Protected({ children }: { children: React.ReactNode }) {
  const { session, loading } = useSession()
  if (loading) return <FullScreenLoading />
  if (!session) return <Navigate to="/login" replace />
  return <>{children}</>
}

function FullScreenLoading() {
  return (
    <div className="grid min-h-dvh place-items-center text-sm text-neutral-500">
      Carregando…
    </div>
  )
}

function Login() {
  return <div className="p-8">[frontend-dev: tela de login]</div>
}

function Dashboard() {
  return <div className="p-8">[frontend-dev: dashboard]</div>
}
