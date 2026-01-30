import { Moon, Bell, Globe, HelpCircle, Shield, ChevronRight, LogOut } from 'lucide-react';
import { Switch } from '@/app/components/ui/switch';

export default function SettingsScreen() {
  return (
    <div className="h-full flex flex-col bg-white overflow-y-auto">
      {/* Header */}
      <div className="px-6 pt-14 pb-6 bg-white sticky top-0 z-10">
        <h1 className="text-3xl font-bold text-[#1A2B48]">Settings</h1>
        <p className="text-sm text-[#64748B] mt-1">Manage your preferences</p>
      </div>

      {/* Content */}
      <div className="px-6 pb-8 space-y-6">
        {/* Profile Section */}
        <div className="bg-white rounded-[20px] shadow-lg p-6">
          <div className="flex items-center gap-4 mb-4">
            <div className="w-16 h-16 rounded-full bg-gradient-to-br from-[#1A2B48] to-[#3B5998] flex items-center justify-center shadow-lg">
              <span className="text-white font-bold text-xl">JD</span>
            </div>
            <div className="flex-1">
              <h2 className="text-xl font-bold text-[#1A2B48]">John Doe</h2>
              <p className="text-sm text-[#64748B]">john.doe@email.com</p>
            </div>
          </div>
          <button className="w-full py-3 bg-gray-50 rounded-[12px] text-sm font-medium text-[#1A2B48] hover:bg-gray-100 transition-colors">
            Edit Profile
          </button>
        </div>

        {/* Preferences */}
        <div className="bg-white rounded-[20px] shadow-lg p-6 space-y-4">
          <h3 className="text-lg font-bold text-[#1A2B48] mb-4">Preferences</h3>

          {/* Dark Mode */}
          <div className="flex items-center justify-between py-2">
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 rounded-full bg-gray-100 flex items-center justify-center">
                <Moon className="w-5 h-5 text-[#1A2B48]" />
              </div>
              <div>
                <p className="text-sm font-medium text-[#1A2B48]">Dark Mode</p>
                <p className="text-xs text-[#64748B]">Toggle dark theme</p>
              </div>
            </div>
            <Switch />
          </div>

          {/* Blindspot Alerts */}
          <div className="flex items-center justify-between py-2">
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 rounded-full bg-amber-100 flex items-center justify-center">
                <Bell className="w-5 h-5 text-amber-600" />
              </div>
              <div>
                <p className="text-sm font-medium text-[#1A2B48]">Blindspot Alerts</p>
                <p className="text-xs text-[#64748B]">Notify about missed perspectives</p>
              </div>
            </div>
            <Switch defaultChecked />
          </div>

          {/* Region Settings */}
          <button className="w-full flex items-center justify-between py-2">
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 rounded-full bg-blue-100 flex items-center justify-center">
                <Globe className="w-5 h-5 text-blue-600" />
              </div>
              <div className="text-left">
                <p className="text-sm font-medium text-[#1A2B48]">Region Settings</p>
                <p className="text-xs text-[#64748B]">United States</p>
              </div>
            </div>
            <ChevronRight className="w-5 h-5 text-[#64748B]" />
          </button>
        </div>

        {/* Support & Info */}
        <div className="bg-white rounded-[20px] shadow-lg p-6 space-y-4">
          <h3 className="text-lg font-bold text-[#1A2B48] mb-4">Support & Info</h3>

          {/* Help Center */}
          <button className="w-full flex items-center justify-between py-2">
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 rounded-full bg-purple-100 flex items-center justify-center">
                <HelpCircle className="w-5 h-5 text-purple-600" />
              </div>
              <p className="text-sm font-medium text-[#1A2B48]">Help Center</p>
            </div>
            <ChevronRight className="w-5 h-5 text-[#64748B]" />
          </button>

          {/* Privacy Policy */}
          <button className="w-full flex items-center justify-between py-2">
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 rounded-full bg-green-100 flex items-center justify-center">
                <Shield className="w-5 h-5 text-green-600" />
              </div>
              <p className="text-sm font-medium text-[#1A2B48]">Privacy Policy</p>
            </div>
            <ChevronRight className="w-5 h-5 text-[#64748B]" />
          </button>
        </div>

        {/* Logout */}
        <button className="w-full flex items-center justify-center gap-2 py-4 bg-red-50 rounded-[20px] text-red-600 font-semibold hover:bg-red-100 transition-colors">
          <LogOut className="w-5 h-5" />
          <span>Log Out</span>
        </button>

        {/* Version */}
        <div className="text-center pb-4">
          <p className="text-xs text-[#94A3B8]">Version 1.0.0</p>
        </div>
      </div>
    </div>
  );
}
