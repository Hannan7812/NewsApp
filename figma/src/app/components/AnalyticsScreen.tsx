import { PieChart, Pie, Cell, BarChart, Bar, XAxis, YAxis, ResponsiveContainer } from 'recharts';
import { TrendingUp, Eye, BookOpen } from 'lucide-react';

// Mock analytics data
const mediaDietData = [
  { name: 'Left', value: 42, color: '#3B82F6' },
  { name: 'Center', value: 28, color: '#94A3B8' },
  { name: 'Right', value: 30, color: '#EF4444' },
];

const blindspotData = [
  { category: 'Politics', missed: 12 },
  { category: 'Tech', missed: 8 },
  { category: 'Business', missed: 15 },
  { category: 'Health', missed: 5 },
  { category: 'Science', missed: 7 },
];

const readingStats = [
  { icon: BookOpen, label: 'Articles Read', value: '247', color: 'from-blue-500 to-blue-600' },
  { icon: Eye, label: 'Perspectives Viewed', value: '156', color: 'from-purple-500 to-purple-600' },
  { icon: TrendingUp, label: 'Balance Score', value: '78%', color: 'from-green-500 to-green-600' },
];

export default function AnalyticsScreen() {
  return (
    <div className="h-full flex flex-col bg-white overflow-y-auto">
      {/* Header */}
      <div className="px-6 pt-14 pb-6 bg-white sticky top-0 z-10">
        <h1 className="text-3xl font-bold text-[#1A2B48]">Your Analytics</h1>
        <p className="text-sm text-[#64748B] mt-1">Track your media consumption</p>
      </div>

      {/* Content */}
      <div className="px-6 pb-8 space-y-6">
        {/* Quick Stats */}
        <div className="grid grid-cols-1 gap-3">
          {readingStats.map((stat, idx) => {
            const Icon = stat.icon;
            return (
              <div
                key={idx}
                className="bg-white rounded-[20px] shadow-md p-4 flex items-center gap-4"
              >
                <div className={`w-12 h-12 rounded-[12px] bg-gradient-to-br ${stat.color} flex items-center justify-center shadow-lg`}>
                  <Icon className="w-6 h-6 text-white" strokeWidth={2} />
                </div>
                <div className="flex-1">
                  <p className="text-xs text-[#64748B] mb-0.5">{stat.label}</p>
                  <p className="text-2xl font-bold text-[#1A2B48]">{stat.value}</p>
                </div>
              </div>
            );
          })}
        </div>

        {/* Media Diet Pie Chart */}
        <div className="bg-white rounded-[20px] shadow-lg p-6">
          <h2 className="text-xl font-bold text-[#1A2B48] mb-4">My Media Diet</h2>
          <p className="text-sm text-[#64748B] mb-6">Distribution of sources you've read</p>
          
          <div className="flex items-center justify-center mb-6">
            <ResponsiveContainer width="100%" height={200}>
              <PieChart>
                <Pie
                  data={mediaDietData}
                  cx="50%"
                  cy="50%"
                  innerRadius={50}
                  outerRadius={80}
                  paddingAngle={5}
                  dataKey="value"
                >
                  {mediaDietData.map((entry, index) => (
                    <Cell key={`cell-${index}`} fill={entry.color} />
                  ))}
                </Pie>
              </PieChart>
            </ResponsiveContainer>
          </div>

          {/* Legend */}
          <div className="space-y-2">
            {mediaDietData.map((item, idx) => (
              <div key={idx} className="flex items-center justify-between">
                <div className="flex items-center gap-2">
                  <div
                    className="w-3 h-3 rounded-full"
                    style={{ backgroundColor: item.color }}
                  />
                  <span className="text-sm font-medium text-[#1A2B48]">{item.name}</span>
                </div>
                <span className="text-sm font-bold text-[#1A2B48]">{item.value}%</span>
              </div>
            ))}
          </div>
        </div>

        {/* Blindspot Analysis Bar Chart */}
        <div className="bg-white rounded-[20px] shadow-lg p-6">
          <h2 className="text-xl font-bold text-[#1A2B48] mb-4">Blindspot Analysis</h2>
          <p className="text-sm text-[#64748B] mb-6">Stories you may have missed</p>
          
          <ResponsiveContainer width="100%" height={220}>
            <BarChart data={blindspotData}>
              <XAxis
                dataKey="category"
                tick={{ fontSize: 12, fill: '#64748B' }}
                axisLine={false}
                tickLine={false}
              />
              <YAxis
                tick={{ fontSize: 12, fill: '#64748B' }}
                axisLine={false}
                tickLine={false}
              />
              <Bar dataKey="missed" radius={[8, 8, 0, 0]}>
                {blindspotData.map((entry, index) => (
                  <Cell
                    key={`cell-${index}`}
                    fill={index % 2 === 0 ? '#3B82F6' : '#EF4444'}
                  />
                ))}
              </Bar>
            </BarChart>
          </ResponsiveContainer>

          <div className="mt-4 p-3 bg-amber-50 rounded-[12px] border border-amber-200">
            <p className="text-xs text-amber-800 font-medium">
              💡 You've been reading mostly from left-leaning sources. Try exploring different perspectives!
            </p>
          </div>
        </div>

        {/* Weekly Summary */}
        <div className="bg-gradient-to-br from-[#1A2B48] to-[#3B5998] rounded-[20px] shadow-lg p-6 text-white">
          <h3 className="text-lg font-bold mb-2">This Week's Summary</h3>
          <p className="text-sm opacity-90 mb-4">
            You're making great progress in understanding diverse perspectives!
          </p>
          <div className="grid grid-cols-3 gap-3">
            <div className="bg-white/10 backdrop-blur-sm rounded-[12px] p-3 text-center">
              <p className="text-2xl font-bold">32</p>
              <p className="text-xs opacity-90 mt-1">Articles</p>
            </div>
            <div className="bg-white/10 backdrop-blur-sm rounded-[12px] p-3 text-center">
              <p className="text-2xl font-bold">24</p>
              <p className="text-xs opacity-90 mt-1">Sources</p>
            </div>
            <div className="bg-white/10 backdrop-blur-sm rounded-[12px] p-3 text-center">
              <p className="text-2xl font-bold">5.2h</p>
              <p className="text-xs opacity-90 mt-1">Time</p>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
