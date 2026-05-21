using System;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using WPR;
using WPR.Common;
using WPR.Models;

Environment.SetEnvironmentVariable("FNA3D_FORCE_DRIVER", "Vulkan");
SDL2.SDL.SDL_SetHint("FNA3D_FORCE_DRIVER", "Vulkan");

Configuration.Current = new Configuration(Path.Combine(
    Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "WPR"));

var app = ApplicationContext.Current.Applications!
    .AsEnumerable()
    .FirstOrDefault(a => a.ProductId == "cdbc3c2d-7c24-e011-854c-00237de2db9e");

if (app == null)
{
    Console.Error.WriteLine("Tiki Towers not found in applications.db");
    return 1;
}

Console.WriteLine($"Launching {app.Name} ({app.ProductId})...");
await ApplicationLaunch.Start(app);
Console.WriteLine("Game exited normally.");
return 0;
