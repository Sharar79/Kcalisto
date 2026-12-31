using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace KcalistoApp.Models
{
    public class User
    {
        public int UserId { get; set; }
        public string Username { get; set; }
        public string Email { get; set; }
        public string PasswordHash { get; set; }
        public string Role { get; set; } // "User", "Trainer", "Admin"
        public string FullName { get; set; }
        public DateTime? DateOfBirth { get; set; }
        public string Gender { get; set; }
        public decimal? HeightCm { get; set; }
        public decimal? CurrentWeightKg { get; set; }
        public int DailyCalorieGoal { get; set; } = 2000;
        public DateTime CreatedAt { get; set; }
    }
}
