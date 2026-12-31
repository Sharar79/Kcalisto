using KcalistoApp.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace KcalistoApp.Interfaces
{
    public interface IUserRepository
    {
        User GetByUsername(string username);
        User GetById(int userId);
        bool UsernameOrEmailExists(string username, string email);
        int Create(User user);
        void UpdateProfile(User user);
    }
}
