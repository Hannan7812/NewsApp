import { ArrowLeft, Share2 } from 'lucide-react';
import { ImageWithFallback } from '@/app/components/figma/ImageWithFallback';

interface ArticleDetailScreenProps {
  onBack: () => void;
  articleId: string | null;
}

// Mock article data
const articleData: Record<string, any> = {
  'breaking-1': {
    headline: 'Contact Lost With Sriwijaya Air Boeing 737-500 After Take Off',
    summary: 'An Indonesian passenger plane carrying 62 people lost contact with air traffic controllers shortly after takeoff from the nation\'s capital of Jakarta on Saturday, according to state transportation officials.',
    image: 'https://images.unsplash.com/photo-1756744056006-38f5a2afe66d?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxib2VpbmclMjBhaXJwbGFuZSUyMGZseWluZyUyMHNreXxlbnwxfHx8fDE3Njk1ODQ5NTd8MA&ixlib=rb-4.1.0&q=80&w=1080',
    author: 'John Smith',
    timestamp: '10 Jan, 2020',
    spectrum: {
      left: [
        { source: 'CNN', logo: '🔵', headline: 'Indonesian Plane Crash Highlights Safety Concerns' },
        { source: 'MSNBC', logo: '🔵', headline: 'Families Demand Answers After Flight Disaster' },
      ],
      center: [
        { source: 'Reuters', logo: '⚪', headline: 'Sriwijaya Air Flight 182 Loses Contact After Takeoff' },
        { source: 'AP News', logo: '⚪', headline: 'Indonesian Authorities Launch Search Operation' },
      ],
      right: [
        { source: 'Fox News', logo: '🔴', headline: 'Boeing 737 Goes Missing Over Indonesian Waters' },
        { source: 'Wall Street Journal', logo: '🔴', headline: 'Aviation Industry Faces New Challenge' },
      ],
    },
  },
  'news-1': {
    headline: 'Climate Activists Block Major Highway in Protest',
    summary: 'Environmental activists staged a demonstration blocking a major highway during rush hour, calling for immediate action on climate change legislation.',
    image: 'https://images.unsplash.com/photo-1627593561571-f4eab5818365?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxjbGltYXRlJTIwY2hhbmdlJTIwcHJvdGVzdHxlbnwxfHx8fDE3Njk0OTQ0Njh8MA&ixlib=rb-4.1.0&q=80&w=1080',
    author: 'Sarah Johnson',
    timestamp: '2 hours ago',
    spectrum: {
      left: [
        { source: 'The Guardian', logo: '🔵', headline: 'Brave Activists Take Stand Against Climate Crisis' },
        { source: 'HuffPost', logo: '🔵', headline: 'Climate Protesters Demand Immediate Action' },
      ],
      center: [
        { source: 'BBC', logo: '⚪', headline: 'Highway Blocked by Climate Change Demonstrators' },
        { source: 'NPR', logo: '⚪', headline: 'Environmental Group Stages Highway Protest' },
      ],
      right: [
        { source: 'The Daily Wire', logo: '🔴', headline: 'Traffic Chaos as Activists Block Commuters' },
        { source: 'New York Post', logo: '🔴', headline: 'Eco-Protesters Cause Major Highway Disruption' },
      ],
    },
  },
};

export default function ArticleDetailScreen({ onBack, articleId }: ArticleDetailScreenProps) {
  const article = articleId ? articleData[articleId] : null;

  if (!article) {
    return (
      <div className="h-full flex items-center justify-center">
        <p className="text-[#64748B]">Article not found</p>
      </div>
    );
  }

  return (
    <div className="h-full flex flex-col bg-white overflow-y-auto">
      {/* Header */}
      <div className="px-6 pt-14 pb-4 bg-white sticky top-0 z-10 border-b border-gray-100">
        <div className="flex items-center justify-between">
          <button
            onClick={onBack}
            className="w-10 h-10 flex items-center justify-center rounded-full hover:bg-gray-100 transition-colors"
          >
            <ArrowLeft className="w-5 h-5 text-[#1A2B48]" />
          </button>
          <button className="w-10 h-10 flex items-center justify-center rounded-full hover:bg-gray-100 transition-colors">
            <Share2 className="w-5 h-5 text-[#1A2B48]" />
          </button>
        </div>
      </div>

      {/* Content */}
      <div className="pb-8">
        {/* Hero Image */}
        <div className="w-full h-64 mb-6">
          <ImageWithFallback
            src={article.image}
            alt={article.headline}
            className="w-full h-full object-cover"
          />
        </div>

        <div className="px-6 space-y-6">
          {/* Article Header */}
          <div>
            <h1 className="text-2xl font-bold text-[#1A2B48] mb-3 leading-tight">
              {article.headline}
            </h1>

            <div className="flex items-center gap-3 text-sm text-[#64748B]">
              <div className="w-8 h-8 rounded-full bg-gradient-to-br from-[#1A2B48] to-[#3B5998] flex items-center justify-center">
                <span className="text-white text-xs font-semibold">
                  {article.author.split(' ').map((n: string) => n[0]).join('')}
                </span>
              </div>
              <div>
                <p className="font-medium text-[#1A2B48]">{article.author}</p>
                <p className="text-xs">{article.timestamp}</p>
              </div>
            </div>
          </div>

          {/* Summary */}
          <div className="p-4 bg-gray-50 rounded-[20px]">
            <p className="text-sm text-[#64748B] leading-relaxed">
              {article.summary}
            </p>
          </div>

          {/* Across the Spectrum Section */}
          <div className="space-y-4">
            <div className="flex items-center gap-2">
              <div className="h-0.5 flex-1 bg-gradient-to-r from-[#3B82F6] via-[#94A3B8] to-[#EF4444]" />
            </div>
            
            <h2 className="text-xl font-bold text-[#1A2B48] text-center">
              Across the Spectrum
            </h2>
            
            <p className="text-sm text-[#64748B] text-center mb-4">
              See how different sources cover this story
            </p>

            {/* Three Columns */}
            <div className="space-y-3">
              {/* Left */}
              <div className="bg-blue-50 rounded-[20px] p-4 border-2 border-[#3B82F6]/20">
                <div className="flex items-center gap-2 mb-3">
                  <div className="w-2 h-2 rounded-full bg-[#3B82F6]" />
                  <h3 className="text-sm font-bold text-[#3B82F6] uppercase tracking-wide">
                    Left
                  </h3>
                </div>
                
                <div className="space-y-3">
                  {article.spectrum.left.map((item: any, idx: number) => (
                    <div key={idx} className="bg-white rounded-[12px] p-3 shadow-sm">
                      <div className="flex items-start gap-2">
                        <span className="text-xl">{item.logo}</span>
                        <div className="flex-1 min-w-0">
                          <p className="text-xs font-semibold text-[#1A2B48] mb-1">
                            {item.source}
                          </p>
                          <p className="text-xs text-[#64748B] leading-snug">
                            {item.headline}
                          </p>
                        </div>
                      </div>
                    </div>
                  ))}
                </div>
              </div>

              {/* Center */}
              <div className="bg-gray-50 rounded-[20px] p-4 border-2 border-gray-200">
                <div className="flex items-center gap-2 mb-3">
                  <div className="w-2 h-2 rounded-full bg-[#94A3B8]" />
                  <h3 className="text-sm font-bold text-[#94A3B8] uppercase tracking-wide">
                    Center
                  </h3>
                </div>
                
                <div className="space-y-3">
                  {article.spectrum.center.map((item: any, idx: number) => (
                    <div key={idx} className="bg-white rounded-[12px] p-3 shadow-sm">
                      <div className="flex items-start gap-2">
                        <span className="text-xl">{item.logo}</span>
                        <div className="flex-1 min-w-0">
                          <p className="text-xs font-semibold text-[#1A2B48] mb-1">
                            {item.source}
                          </p>
                          <p className="text-xs text-[#64748B] leading-snug">
                            {item.headline}
                          </p>
                        </div>
                      </div>
                    </div>
                  ))}
                </div>
              </div>

              {/* Right */}
              <div className="bg-red-50 rounded-[20px] p-4 border-2 border-[#EF4444]/20">
                <div className="flex items-center gap-2 mb-3">
                  <div className="w-2 h-2 rounded-full bg-[#EF4444]" />
                  <h3 className="text-sm font-bold text-[#EF4444] uppercase tracking-wide">
                    Right
                  </h3>
                </div>
                
                <div className="space-y-3">
                  {article.spectrum.right.map((item: any, idx: number) => (
                    <div key={idx} className="bg-white rounded-[12px] p-3 shadow-sm">
                      <div className="flex items-start gap-2">
                        <span className="text-xl">{item.logo}</span>
                        <div className="flex-1 min-w-0">
                          <p className="text-xs font-semibold text-[#1A2B48] mb-1">
                            {item.source}
                          </p>
                          <p className="text-xs text-[#64748B] leading-snug">
                            {item.headline}
                          </p>
                        </div>
                      </div>
                    </div>
                  ))}
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
