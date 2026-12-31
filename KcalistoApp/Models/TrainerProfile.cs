using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace KcalistoApp.Models
{
    public class TrainerProfile
    {
        public int TrainerProfileId { get; set; }
        public int UserId { get; set; }
        public string FullName { get; set; } // Convenience field from JOIN with USERS
        public string Specialization { get; set; }
        public string Credentials { get; set; }
        public string Bio { get; set; }
        public decimal HourlyRate { get; set; }
        public decimal AverageRating { get; set; }
        public int TotalRatingsCount { get; set; }
        public bool IsAcceptingClients { get; set; }
        public DateTime CreatedAt { get; set; }
    }
}
