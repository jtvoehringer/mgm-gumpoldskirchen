import type { NextConfig } from 'next'

// Content-Security-Policy vorerst nur im Beobachtungsmodus (Report-Only): Verstöße erscheinen
// in der Browser-Konsole, blockiert wird nichts. Nach einigen Wochen ohne Meldungen auf
// `Content-Security-Policy` umstellen.
const csp = [
  "default-src 'self'",
  "script-src 'self' 'unsafe-inline'",
  "style-src 'self' 'unsafe-inline'",
  "img-src 'self' data: blob: https://*.supabase.co",
  "font-src 'self' data:",
  "connect-src 'self' https://*.supabase.co wss://*.supabase.co",
  "frame-ancestors 'none'",
  "base-uri 'self'",
  "form-action 'self'",
  "object-src 'none'",
].join('; ')

const sicherheitsHeader = [
  { key: 'X-Frame-Options', value: 'SAMEORIGIN' },
  { key: 'X-Content-Type-Options', value: 'nosniff' },
  { key: 'Referrer-Policy', value: 'strict-origin-when-cross-origin' },
  { key: 'Permissions-Policy', value: 'camera=(), microphone=(), geolocation=()' },
  { key: 'Content-Security-Policy-Report-Only', value: csp },
]

const nextConfig: NextConfig = {
  serverExternalPackages: ['nodemailer'],
  async headers() {
    return [{ source: '/:path*', headers: sicherheitsHeader }]
  },
}

export default nextConfig
