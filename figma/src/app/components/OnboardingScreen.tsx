import { useState } from 'react';
import { Sparkles } from 'lucide-react';

interface OnboardingScreenProps {
  onStart: () => void;
}

const topics = [
  'Politics',
  'Technology',
  'Science',
  'Business',
  'Health',
  'Entertainment',
  'Sports',
  'Environment',
  'Education',
  'World News',
];

export default function OnboardingScreen({ onStart }: OnboardingScreenProps) {
  const [selectedTopics, setSelectedTopics] = useState<string[]>([]);

  const toggleTopic = (topic: string) => {
    if (selectedTopics.includes(topic)) {
      setSelectedTopics(selectedTopics.filter(t => t !== topic));
    } else {
      setSelectedTopics([...selectedTopics, topic]);
    }
  };

  return (
    <div className="h-full flex flex-col bg-white px-6 pt-16 pb-8">
      {/* Splash/Header Section */}
      <div className="flex flex-col items-center text-center mb-12">
        <div className="w-20 h-20 rounded-full bg-gradient-to-br from-[#1A2B48] to-[#3B5998] flex items-center justify-center mb-6 shadow-lg">
          <Sparkles className="w-10 h-10 text-white" strokeWidth={2} />
        </div>
        
        <h1 className="text-4xl font-bold text-[#1A2B48] mb-3 tracking-tight">
          See the Full Picture
        </h1>
        
        <p className="text-lg text-[#64748B] max-w-[280px]">
          Break free from your filter bubble. Compare perspectives across the political spectrum.
        </p>
      </div>

      {/* Personalization Section */}
      <div className="flex-1">
        <h2 className="text-xl font-semibold text-[#1A2B48] mb-4">
          Personalize Your Feed
        </h2>
        
        <p className="text-sm text-[#64748B] mb-6">
          Select topics you care about
        </p>

        {/* Topic Chips Grid */}
        <div className="grid grid-cols-2 gap-3">
          {topics.map((topic) => {
            const isSelected = selectedTopics.includes(topic);
            
            return (
              <button
                key={topic}
                onClick={() => toggleTopic(topic)}
                className={`
                  px-4 py-4 rounded-[20px] font-medium text-sm transition-all
                  ${isSelected 
                    ? 'bg-[#1A2B48] text-white shadow-lg shadow-[#1A2B48]/20' 
                    : 'bg-white text-[#64748B] border-2 border-gray-200 hover:border-[#1A2B48]/30'
                  }
                `}
              >
                {topic}
              </button>
            );
          })}
        </div>
      </div>

      {/* CTA Button */}
      <button
        onClick={onStart}
        disabled={selectedTopics.length === 0}
        className={`
          w-full py-4 rounded-[20px] font-semibold text-lg shadow-lg transition-all
          ${selectedTopics.length > 0
            ? 'bg-[#1A2B48] text-white shadow-[#1A2B48]/30 hover:bg-[#243854]'
            : 'bg-gray-200 text-gray-400 cursor-not-allowed'
          }
        `}
      >
        Start Reading
      </button>
    </div>
  );
}
