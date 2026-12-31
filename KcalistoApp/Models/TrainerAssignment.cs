using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace KcalistoApp.Models
{
    public class TrainerAssignment
    {
        public int AssignmentId { get; set; }
        public int TrainerProfileId { get; set; }
        public int ClientUserId { get; set; }
        public string Status { get; set; } // "Active", "Paused", "Completed", "Cancelled"
        public DateTime AssignedAt { get; set; }
        public DateTime? EndedAt { get; set; }
    }
}
