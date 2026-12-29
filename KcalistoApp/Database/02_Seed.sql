-- Kcalisto Seed Data (Safe to re-run)

-- 1. Sample Users (Passwords here are placeholders for dev/testing; hash them in C# AuthService later)
IF NOT EXISTS (SELECT 1 FROM dbo.USERS WHERE Username = N'alex_user')
BEGIN
    INSERT INTO dbo.USERS (Username, Email, PasswordHash, Role, FullName, DateOfBirth, Gender, HeightCm, CurrentWeightKg, DailyCalorieGoal)
    VALUES (N'alex_user', N'alex@kcalisto.test', N'DEMO_HASH_1234', N'User', N'Alex Rahman', '2003-05-14', N'Male', 175.00, 76.50, 2200);
END;

IF NOT EXISTS (SELECT 1 FROM dbo.USERS WHERE Username = N'coach_sara')
BEGIN
    INSERT INTO dbo.USERS (Username, Email, PasswordHash, Role, FullName, DateOfBirth, Gender, HeightCm, CurrentWeightKg, DailyCalorieGoal)
    VALUES (N'coach_sara', N'sara@kcalisto.test', N'DEMO_HASH_1234', N'Trainer', N'Sara Karim', '1995-08-22', N'Female', 166.00, 60.00, 1900);
END;

IF NOT EXISTS (SELECT 1 FROM dbo.USERS WHERE Username = N'coach_rafiq')
BEGIN
    INSERT INTO dbo.USERS (Username, Email, PasswordHash, Role, FullName, DateOfBirth, Gender, HeightCm, CurrentWeightKg, DailyCalorieGoal)
    VALUES (N'coach_rafiq', N'rafiq@kcalisto.test', N'DEMO_HASH_1234', N'Trainer', N'Rafiq Hasan', '1992-11-03', N'Male', 180.00, 82.00, 2600);
END;
GO

-- 2. Trainer Profiles
DECLARE @SaraUserId INT = (SELECT UserId FROM dbo.USERS WHERE Username = N'coach_sara');
DECLARE @RafiqUserId INT = (SELECT UserId FROM dbo.USERS WHERE Username = N'coach_rafiq');

IF NOT EXISTS (SELECT 1 FROM dbo.TRAINER_PROFILES WHERE UserId = @SaraUserId)
BEGIN
    INSERT INTO dbo.TRAINER_PROFILES (UserId, Specialization, Credentials, Bio, HourlyRate, AverageRating, TotalRatingsCount, IsAcceptingClients)
    VALUES (@SaraUserId, N'Fat Loss & Nutrition', N'ACE Certified PT', N'Helping beginners build sustainable eating habits and lean physiques.', 1200.00, 4.90, 1, 1);
END;

IF NOT EXISTS (SELECT 1 FROM dbo.TRAINER_PROFILES WHERE UserId = @RafiqUserId)
BEGIN
    INSERT INTO dbo.TRAINER_PROFILES (UserId, Specialization, Credentials, Bio, HourlyRate, AverageRating, TotalRatingsCount, IsAcceptingClients)
    VALUES (@RafiqUserId, N'Strength & Hypertrophy', N'NASM-CPT', N'Progressive overload and powerbuilding coach.', 1500.00, 0.00, 0, 1);
END;
GO

-- 3. Food Catalog
IF NOT EXISTS (SELECT 1 FROM dbo.FOOD_CATALOG WHERE FoodName = N'Chicken Breast (Grilled)')
BEGIN
    INSERT INTO dbo.FOOD_CATALOG (FoodName, CaloriesPer100g, ProteinGrams, CarbsGrams, FatGrams, IsCustom)
    VALUES
        (N'Chicken Breast (Grilled)', 165, 31.0, 0.0, 3.6, 0),
        (N'Steamed White Rice', 130, 2.7, 28.0, 0.3, 0),
        (N'Boiled Egg', 155, 13.0, 1.1, 11.0, 0),
        (N'Oats (Dry)', 389, 16.9, 66.3, 6.9, 0),
        (N'Banana', 89, 1.1, 22.8, 0.3, 0),
        (N'Dal (Lentil Soup)', 116, 9.0, 20.0, 0.4, 0);
END;
GO

-- 4. Exercise Catalog
IF NOT EXISTS (SELECT 1 FROM dbo.EXERCISE_CATALOG WHERE ExerciseName = N'Running (Moderate)')
BEGIN
    INSERT INTO dbo.EXERCISE_CATALOG (ExerciseName, ExerciseType, MetValue)
    VALUES
        (N'Running (Moderate)', N'Cardio', 9.80),
        (N'Brisk Walking', N'Cardio', 3.80),
        (N'Weight Training (Moderate)', N'Strength', 5.00),
        (N'Push-Ups / Calisthenics', N'Strength', 6.00),
        (N'Yoga / Stretching', N'Flexibility', 2.50);
END;
GO

-- 5. Sample Assignment & Review (for Uber-style rating demo)
DECLARE @ClientId INT = (SELECT UserId FROM dbo.USERS WHERE Username = N'alex_user');
DECLARE @SaraProfileId INT = (
    SELECT tp.TrainerProfileId
    FROM dbo.TRAINER_PROFILES tp
    INNER JOIN dbo.USERS u ON tp.UserId = u.UserId
    WHERE u.Username = N'coach_sara'
);

IF NOT EXISTS (SELECT 1 FROM dbo.TRAINER_ASSIGNMENTS WHERE TrainerProfileId = @SaraProfileId AND ClientUserId = @ClientId)
BEGIN
    INSERT INTO dbo.TRAINER_ASSIGNMENTS (TrainerProfileId, ClientUserId, Status)
    VALUES (@SaraProfileId, @ClientId, N'Completed');

    DECLARE @NewAssignmentId INT = SCOPE_IDENTITY();

    INSERT INTO dbo.TRAINER_REVIEWS (AssignmentId, TrainerProfileId, ClientUserId, RatingScore, ReviewComment)
    VALUES (@NewAssignmentId, @SaraProfileId, @ClientId, 5, N'Clear meal plan and super responsive check-ins!');
END;
GO
