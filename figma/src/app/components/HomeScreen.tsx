import { Search, Clock, CheckCircle2, AlertCircle } from 'lucide-react';
import { ImageWithFallback } from '@/app/components/figma/ImageWithFallback';

interface HomeScreenProps {
  onArticleClick: (articleId: string) => void;
}

// Mock news data
const breakingNews = {
  id: 'breaking-1',
  headline: 'Contact Lost With Sriwijaya Air Boeing 737-500 After Take Off',
  image: 'https://images.unsplash.com/photo-1756744056006-38f5a2afe66d?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxib2VpbmclMjBhaXJwbGFuZSUyMGZseWluZyUyMHNreXxlbnwxfHx8fDE3Njk1ODQ5NTd8MA&ixlib=rb-4.1.0&q=80&w=1080',
  timestamp: '10 Jan, 2020',
  biasDistribution: { left: 45, center: 30, right: 25 }
};

const newsItems = [
  {
    id: 'news-1',
    headline: 'Climate Activists Block Major Highway in Protest',
    thumbnail: 'https://images.unsplash.com/photo-1627593561571-f4eab5818365?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxjbGltYXRlJTIwY2hhbmdlJTIwcHJvdGVzdHxlbnwxfHx8fDE3Njk0OTQ0Njh8MA&ixlib=rb-4.1.0&q=80&w=1080',
    timestamp: '2 hours ago',
    badge: 'High Factuality',
    badgeType: 'success' as const,
  },
  {
    id: 'news-2',
    headline: 'New AI Technology Revolutionizes Medical Diagnosis',
    thumbnail: 'https://images.unsplash.com/photo-1568952433726-3896e3881c65?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHx0ZWNobm9sb2d5JTIwaW5ub3ZhdGlvbnxlbnwxfHx8fDE3Njk1ODM3NzF8MA&ixlib=rb-4.1.0&q=80&w=1080',
    timestamp: '5 hours ago',
    badge: 'High Factuality',
    badgeType: 'success' as const,
  },
  {
    id: 'news-3',
    headline: 'Federal Reserve Announces Interest Rate Decision',
    thumbnail: 'https://images.unsplash.com/photo-1496180470114-6ef490f3ff22?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxidXNpbmVzcyUyMG1lZXRpbmclMjBwcm9mZXNzaW9uYWx8ZW58MXx8fHwxNzY5NDgwNzc1fDA&ixlib=rb-4.1.0&q=80&w=1080',
    timestamp: '7 hours ago',
    badge: 'Mixed Reporting',
    badgeType: 'warning' as const,
  },
];

export default function HomeScreen({ onArticleClick }: HomeScreenProps) {
  return (
    <div className="h-full flex flex-col bg-white overflow-y-auto">
      {/* Header */}
      <div className="px-6 pt-14 pb-4 bg-white sticky top-0 z-10">
        <div className="flex items-center justify-between mb-4">
          <div className="flex items-center gap-2">
            <div className="w-10 h-10 rounded-full bg-gradient-to-br from-[#1A2B48] to-[#3B5998] flex items-center justify-center">
              <span className="text-white font-bold text-sm">JD</span>
            </div>
            <div>
              <p className="text-xs text-[#64748B]">10 Jan, 2021</p>
            </div>
          </div>
          <button className="w-10 h-10 flex items-center justify-center rounded-full hover:bg-gray-100 transition-colors">
            <Search className="w-5 h-5 text-[#1A2B48]" />
          </button>
        </div>
      </div>

      {/* Content */}
      <div className="px-6 pb-6 space-y-6">
        {/* Breaking News Section */}
        <div>
          <h2 className="text-2xl font-bold text-[#1A2B48] mb-4">Breaking News</h2>
          
          <button
            onClick={() => onArticleClick(breakingNews.id)}
            className="w-full text-left"
          >
            <div className="bg-white rounded-[20px] shadow-lg hover:shadow-xl transition-all overflow-hidden">
              {/* Image */}
              <div className="relative w-full h-48">
                <ImageWithFallback
                  src={breakingNews.image}
                  alt={breakingNews.headline}
                  className="w-full h-full object-cover"
                />
              </div>

              {/* Content */}
              <div className="p-5">
                <h3 className="text-lg font-bold text-[#1A2B48] mb-2 line-clamp-2">
                  {breakingNews.headline}
                </h3>

                <div className="flex items-center gap-2 mb-4">
                  <Clock className="w-4 h-4 text-[#64748B]" />
                  <span className="text-sm text-[#64748B]">{breakingNews.timestamp}</span>
                </div>

                {/* Bias Bar */}
                <div className="space-y-2">
                  <p className="text-xs font-semibold text-[#64748B] uppercase tracking-wide">
                    Coverage Distribution
                  </p>
                  <div className="flex h-2 rounded-full overflow-hidden">
                    <div
                      className="bg-[#3B82F6]"
                      style={{ width: `${breakingNews.biasDistribution.left}%` }}
                    />
                    <div
                      className="bg-[#94A3B8]"
                      style={{ width: `${breakingNews.biasDistribution.center}%` }}
                    />
                    <div
                      className="bg-[#EF4444]"
                      style={{ width: `${breakingNews.biasDistribution.right}%` }}
                    />
                  </div>
                  <div className="flex justify-between text-xs">
                    <span className="text-[#3B82F6] font-medium">{breakingNews.biasDistribution.left}% Left</span>
                    <span className="text-[#94A3B8] font-medium">{breakingNews.biasDistribution.center}% Center</span>
                    <span className="text-[#EF4444] font-medium">{breakingNews.biasDistribution.right}% Right</span>
                  </div>
                </div>
              </div>
            </div>
          </button>
        </div>

        {/* Latest News Section */}
        <div>
          <h2 className="text-xl font-bold text-[#1A2B48] mb-4">Latest News</h2>
          
          <div className="space-y-4">
            {newsItems.map((item) => (
              <button
                key={item.id}
                onClick={() => onArticleClick(item.id)}
                className="w-full text-left"
              >
                <div className="bg-white rounded-[20px] shadow-md hover:shadow-lg transition-all p-4 flex gap-4">
                  {/* Thumbnail */}
                  <div className="w-24 h-24 rounded-[12px] overflow-hidden flex-shrink-0">
                    <ImageWithFallback
                      src={item.thumbnail}
                      alt={item.headline}
                      className="w-full h-full object-cover"
                    />
                  </div>

                  {/* Content */}
                  <div className="flex-1 flex flex-col justify-between min-w-0">
                    <h3 className="text-sm font-semibold text-[#1A2B48] line-clamp-2 mb-2">
                      {item.headline}
                    </h3>

                    <div className="flex items-center justify-between gap-2">
                      <div className="flex items-center gap-1.5">
                        <Clock className="w-3.5 h-3.5 text-[#64748B]" />
                        <span className="text-xs text-[#64748B]">{item.timestamp}</span>
                      </div>

                      <div className={`
                        flex items-center gap-1 px-2 py-1 rounded-full text-xs font-medium
                        ${item.badgeType === 'success' 
                          ? 'bg-green-50 text-green-700' 
                          : 'bg-amber-50 text-amber-700'
                        }
                      `}>
                        {item.badgeType === 'success' 
                          ? <CheckCircle2 className="w-3 h-3" />
                          : <AlertCircle className="w-3 h-3" />
                        }
                        <span className="whitespace-nowrap">{item.badge}</span>
                      </div>
                    </div>
                  </div>
                </div>
              </button>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
}
