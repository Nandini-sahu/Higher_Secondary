using System.Diagnostics;
using Kalinga_Higher_Secondary_School.Models;
using Microsoft.AspNetCore.Mvc;

namespace Kalinga_Higher_Secondary_School.Controllers
{
    public class HomeController : Controller
    {
        private readonly ILogger<HomeController> _logger;

        public HomeController(ILogger<HomeController> logger)
        {
            _logger = logger;
        }

        public IActionResult Index()
        {
            return View();
        }
        public IActionResult About()
        {
            return View();
        }
        public IActionResult Academics()
        {
            return View();
        }
        public IActionResult CourseDetails()
        {
            return View();
        }
        public IActionResult NewsandEvent()
        {
            return View();
        }
        public IActionResult Faculty()
        {
            return View();
        }
        public IActionResult FacultyDetails()
        {
            return View();
        }
        public IActionResult Facilities()
        {
            return View();
        }
        public IActionResult Gallery()
        {
            return View();
        }

        
        public IActionResult Contact()
        {
            return View();
        }
        public IActionResult Privacy()
        {
            return View();
        }
        public IActionResult commerce()
        {
            return View();
        }
        public IActionResult Arts()
        {
            return View();
        }
        public IActionResult CoCurricular()
        {
            return View();
        }
        public IActionResult SkillDevelopment()
        {
            return View();
        }
        public IActionResult LabsAndFacilities()
        {
            return View();
        }





        [ResponseCache(Duration = 0, Location = ResponseCacheLocation.None, NoStore = true)]
        public IActionResult Error()
        {
            return View(new ErrorViewModel { RequestId = Activity.Current?.Id ?? HttpContext.TraceIdentifier });
        }
    }
}
