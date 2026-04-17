export default function HomePage() {
  return (
    <main className="min-h-screen flex items-center justify-center p-8">
      <div className="text-center space-y-8">
        <h1 className="text-display-hero font-display font-bold text-primary animate-float">
          RIVALA
        </h1>
        
        <p className="text-body-large text-foreground">
          Le foot, en live, entre rivaux.
        </p>
        
        <div className="space-y-4">
          <p className="text-caption text-muted-foreground">
            Bootstrap S0 — Coming Soon
          </p>
          
          <div className="flex gap-4 justify-center text-micro text-muted-foreground">
            <span>🇫🇷 Français</span>
            <span>🇸🇦 العربية</span>
            <span>🇬🇧 English</span>
          </div>
        </div>
        
        <div className="pt-8">
          <div className="inline-block px-6 py-3 rounded-xl bg-surface-2 border border-white/5">
            <p className="text-caption text-secondary-foreground">
              Version 0.1.0-alpha
            </p>
          </div>
        </div>
      </div>
    </main>
  )
}
