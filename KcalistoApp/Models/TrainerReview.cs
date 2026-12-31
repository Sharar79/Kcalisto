using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace KcalistoApp.Models
{
    public class TrainerReview
    {
        public int ReviewId { get; set; }
        public int AssignmentId { get; set; }
        public int TrainerProfileId { get; set; }
        public int ClientUserId { get; set; }
        public int RatingScore { get; set; } // 1 to 5
        public string ReviewComment { get; set; }
        public DateTime CreatedAt { get; set; }
    }
}
