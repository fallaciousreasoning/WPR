using DesktopNotifications;

#if __ANDROID__
using DesktopNotifications.Android;
#elif LINUX_DESKTOP
using DesktopNotifications.FreeDesktop;
#else
using DesktopNotifications.Windows;
#endif

using System.Runtime.InteropServices;
using System;

namespace WPR.Common
{
    public static class NativeUI
    {
        public static INotificationManager? NotificationManager { get; set; }

        public static void Initialize(object? hostControl = null)
        {
#if __ANDROID__
            NotificationManager = new AndroidNotificationManager((hostControl as Android.Content.Context)!);
#elif LINUX_DESKTOP
            if (RuntimeInformation.IsOSPlatform(OSPlatform.Linux))
            {
                var manager = new FreeDesktopNotificationManager();
                NotificationManager = manager;
                _ = manager.Initialize();
            }
            else
            {
                NotificationManager = null;
            }
#else
            if (RuntimeInformation.IsOSPlatform(OSPlatform.Windows))
            {
                NotificationManager = new WindowsNotificationManager();
            }
            else if (RuntimeInformation.IsOSPlatform(OSPlatform.OSX))
            {
                NotificationManager = null;
            }
            else
            {
                NotificationManager = null;
            }
#endif
        }
    }
}
