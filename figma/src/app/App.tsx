import { useState } from 'react';
import OnboardingScreen from '@/app/components/OnboardingScreen';
import HomeScreen from '@/app/components/HomeScreen';
import ArticleDetailScreen from '@/app/components/ArticleDetailScreen';
import AnalyticsScreen from '@/app/components/AnalyticsScreen';
import SettingsScreen from '@/app/components/SettingsScreen';
import BottomNavigation from '@/app/components/BottomNavigation';

export default function App() {
  const [currentScreen, setCurrentScreen] = useState<'onboarding' | 'home' | 'article' | 'explore' | 'analytics' | 'settings'>('onboarding');
  const [selectedArticleId, setSelectedArticleId] = useState<string | null>(null);

  const handleStartReading = () => {
    setCurrentScreen('home');
  };

  const handleArticleClick = (articleId: string) => {
    setSelectedArticleId(articleId);
    setCurrentScreen('article');
  };

  const handleBackToHome = () => {
    setCurrentScreen('home');
    setSelectedArticleId(null);
  };

  const handleNavigate = (screen: 'home' | 'explore' | 'analytics' | 'settings') => {
    setCurrentScreen(screen);
    setSelectedArticleId(null);
  };

  return (
    <div className="size-full flex items-center justify-center bg-[#F5F7FA]">
      {/* Mobile Frame Container */}
      <div className="relative w-[390px] h-[844px] bg-white rounded-[40px] shadow-2xl overflow-hidden">
        {/* Screen Content */}
        <div className="h-full flex flex-col">
          {/* Main Content Area */}
          <div className="flex-1 overflow-hidden">
            {currentScreen === 'onboarding' && <OnboardingScreen onStart={handleStartReading} />}
            {currentScreen === 'home' && <HomeScreen onArticleClick={handleArticleClick} />}
            {currentScreen === 'article' && <ArticleDetailScreen onBack={handleBackToHome} articleId={selectedArticleId} />}
            {currentScreen === 'explore' && <HomeScreen onArticleClick={handleArticleClick} />}
            {currentScreen === 'analytics' && <AnalyticsScreen />}
            {currentScreen === 'settings' && <SettingsScreen />}
          </div>

          {/* Bottom Navigation - Hide on onboarding and article detail */}
          {currentScreen !== 'onboarding' && currentScreen !== 'article' && (
            <BottomNavigation currentScreen={currentScreen} onNavigate={handleNavigate} />
          )}
        </div>
      </div>
    </div>
  );
}
