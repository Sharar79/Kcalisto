using KcalistoApp.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace KcalistoApp.Interfaces
{
    public interface ITrainerRepository
    {
        List<TrainerProfile> GetAllTrainers(bool acceptingOnly = false);
        TrainerProfile GetByUserId(int userId);
        int CreateAssignment(int trainerProfileId, int clientUserId);
        void SubmitReview(TrainerReview review); // Inserts review + recalculates AverageRating
        List<TrainerReview> GetReviewsForTrainer(int trainerProfileId);
    }
}
