import { Home, Compass, BarChart3, Settings } from 'lucide-react';

interface BottomNavigationProps {
  currentScreen: 'home' | 'explore' | 'analytics' | 'settings';
  onNavigate: (screen: 'home' | 'explore' | 'analytics' | 'settings') => void;
}

export default function BottomNavigation({ currentScreen, onNavigate }: BottomNavigationProps) {
  const tabs = [
    { id: 'home' as const, icon: Home, label: 'Home' },
    { id: 'explore' as const, icon: Compass, label: 'Explore' },
    { id: 'analytics' as const, icon: BarChart3, label: 'Analytics' },
    { id: 'settings' as const, icon: Settings, label: 'Settings' },
  ];

  return (
    <div className="w-full bg-white border-t border-gray-100 px-6 py-2 pb-6">
      <div className="flex items-center justify-between">
        {tabs.map((tab) => {
          const Icon = tab.icon;
          const isActive = currentScreen === tab.id;
          
          return (
            <button
              key={tab.id}
              onClick={() => onNavigate(tab.id)}
              className="flex flex-col items-center gap-1 py-2 px-4 transition-colors"
            >
              <Icon 
                className={`w-6 h-6 ${
                  isActive ? 'text-[#1A2B48]' : 'text-[#94A3B8]'
                }`}
                strokeWidth={isActive ? 2.5 : 2}
              />
              <span 
                className={`text-xs ${
                  isActive ? 'text-[#1A2B48] font-semibold' : 'text-[#94A3B8]'
                }`}
              >
                {tab.label}
              </span>
            </button>
          );
        })}
      </div>
    </div>
  );
}
