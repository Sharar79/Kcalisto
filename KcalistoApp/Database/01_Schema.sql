-- Kcalisto Database Schema (SQL Server / LocalDB)
-- Safe to re-run: checks IF OBJECT_ID before creating tables.

IF OBJECT_ID(N'dbo.USERS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.USERS
    (
        UserId           INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        Username         NVARCHAR(50)      NOT NULL,
        Email            NVARCHAR(120)     NOT NULL,
        PasswordHash     NVARCHAR(256)     NOT NULL,
        Role             NVARCHAR(20)      NOT NULL CONSTRAINT DF_USERS_Role DEFAULT N'User',
        FullName         NVARCHAR(100)     NOT NULL,
        DateOfBirth      DATE              NULL,
        Gender           NVARCHAR(20)      NULL,
        HeightCm         DECIMAL(5,2)      NULL,
        CurrentWeightKg  DECIMAL(5,2)      NULL,
        DailyCalorieGoal INT               NOT NULL CONSTRAINT DF_USERS_DailyCalorieGoal DEFAULT 2000,
        CreatedAt        DATETIME2(0)      NOT NULL CONSTRAINT DF_USERS_CreatedAt DEFAULT SYSUTCDATETIME(),

        CONSTRAINT UQ_USERS_Username UNIQUE (Username),
        CONSTRAINT UQ_USERS_Email UNIQUE (Email),
        CONSTRAINT CK_USERS_Role CHECK (Role IN (N'User', N'Trainer', N'Admin')),
        CONSTRAINT CK_USERS_HeightCm CHECK (HeightCm IS NULL OR HeightCm > 0),
        CONSTRAINT CK_USERS_CurrentWeightKg CHECK (CurrentWeightKg IS NULL OR CurrentWeightKg > 0),
        CONSTRAINT CK_USERS_DailyCalorieGoal CHECK (DailyCalorieGoal > 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.TRAINER_PROFILES', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.TRAINER_PROFILES
    (
        TrainerProfileId  INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        UserId            INT               NOT NULL,
        Specialization    NVARCHAR(100)     NOT NULL,
        Credentials       NVARCHAR(200)     NULL,
        Bio               NVARCHAR(500)     NULL,
        HourlyRate        DECIMAL(8,2)      NOT NULL CONSTRAINT DF_TRAINER_PROFILES_HourlyRate DEFAULT 0.00,
        AverageRating     DECIMAL(3,2)      NOT NULL CONSTRAINT DF_TRAINER_PROFILES_AverageRating DEFAULT 0.00,
        TotalRatingsCount INT               NOT NULL CONSTRAINT DF_TRAINER_PROFILES_TotalRatingsCount DEFAULT 0,
        IsAcceptingClients BIT              NOT NULL CONSTRAINT DF_TRAINER_PROFILES_IsAccepting DEFAULT 1,
        CreatedAt         DATETIME2(0)      NOT NULL CONSTRAINT DF_TRAINER_PROFILES_CreatedAt DEFAULT SYSUTCDATETIME(),

        CONSTRAINT UQ_TRAINER_PROFILES_UserId UNIQUE (UserId),
        CONSTRAINT FK_TRAINER_PROFILES_USERS FOREIGN KEY (UserId) REFERENCES dbo.USERS (UserId),
        CONSTRAINT CK_TRAINER_PROFILES_HourlyRate CHECK (HourlyRate >= 0),
        CONSTRAINT CK_TRAINER_PROFILES_Rating CHECK (AverageRating >= 0.00 AND AverageRating <= 5.00),
        CONSTRAINT CK_TRAINER_PROFILES_Count CHECK (TotalRatingsCount >= 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.TRAINER_ASSIGNMENTS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.TRAINER_ASSIGNMENTS
    (
        AssignmentId     INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        TrainerProfileId INT               NOT NULL,
        ClientUserId     INT               NOT NULL,
        Status           NVARCHAR(20)      NOT NULL CONSTRAINT DF_TRAINER_ASSIGNMENTS_Status DEFAULT N'Active',
        AssignedAt       DATETIME2(0)      NOT NULL CONSTRAINT DF_TRAINER_ASSIGNMENTS_AssignedAt DEFAULT SYSUTCDATETIME(),
        EndedAt          DATETIME2(0)      NULL,

        CONSTRAINT FK_ASSIGNMENTS_TRAINER FOREIGN KEY (TrainerProfileId) REFERENCES dbo.TRAINER_PROFILES (TrainerProfileId),
        CONSTRAINT FK_ASSIGNMENTS_CLIENT FOREIGN KEY (ClientUserId) REFERENCES dbo.USERS (UserId),
        CONSTRAINT CK_ASSIGNMENTS_Status CHECK (Status IN (N'Active', N'Paused', N'Completed', N'Cancelled'))
    );
END;
GO

IF OBJECT_ID(N'dbo.TRAINER_REVIEWS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.TRAINER_REVIEWS
    (
        ReviewId         INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        AssignmentId     INT               NOT NULL,
        TrainerProfileId INT               NOT NULL,
        ClientUserId     INT               NOT NULL,
        RatingScore      INT               NOT NULL,
        ReviewComment    NVARCHAR(500)     NULL,
        CreatedAt        DATETIME2(0)      NOT NULL CONSTRAINT DF_TRAINER_REVIEWS_CreatedAt DEFAULT SYSUTCDATETIME(),

        CONSTRAINT UQ_REVIEWS_AssignmentId UNIQUE (AssignmentId),
        CONSTRAINT FK_REVIEWS_ASSIGNMENT FOREIGN KEY (AssignmentId) REFERENCES dbo.TRAINER_ASSIGNMENTS (AssignmentId),
        CONSTRAINT FK_REVIEWS_TRAINER FOREIGN KEY (TrainerProfileId) REFERENCES dbo.TRAINER_PROFILES (TrainerProfileId),
        CONSTRAINT FK_REVIEWS_CLIENT FOREIGN KEY (ClientUserId) REFERENCES dbo.USERS (UserId),
        CONSTRAINT CK_REVIEWS_RatingScore CHECK (RatingScore BETWEEN 1 AND 5)
    );
END;
GO

IF OBJECT_ID(N'dbo.FOOD_CATALOG', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.FOOD_CATALOG
    (
        FoodId          INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        FoodName        NVARCHAR(120)     NOT NULL,
        CaloriesPer100g INT               NOT NULL,
        ProteinGrams    DECIMAL(6,2)      NOT NULL CONSTRAINT DF_FOOD_Protein DEFAULT 0,
        CarbsGrams      DECIMAL(6,2)      NOT NULL CONSTRAINT DF_FOOD_Carbs DEFAULT 0,
        FatGrams        DECIMAL(6,2)      NOT NULL CONSTRAINT DF_FOOD_Fat DEFAULT 0,
        IsCustom        BIT               NOT NULL CONSTRAINT DF_FOOD_IsCustom DEFAULT 0,

        CONSTRAINT CK_FOOD_Calories CHECK (CaloriesPer100g >= 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.EXERCISE_CATALOG', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.EXERCISE_CATALOG
    (
        ExerciseId   INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        ExerciseName NVARCHAR(120)     NOT NULL,
        ExerciseType NVARCHAR(30)      NOT NULL,
        MetValue     DECIMAL(4,2)      NOT NULL,

        CONSTRAINT CK_EXERCISE_Type CHECK (ExerciseType IN (N'Cardio', N'Strength', N'Flexibility')),
        CONSTRAINT CK_EXERCISE_Met CHECK (MetValue > 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.BMI_RECORDS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.BMI_RECORDS
    (
        BmiRecordId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        UserId      INT               NOT NULL,
        WeightKg    DECIMAL(5,2)      NOT NULL,
        HeightCm    DECIMAL(5,2)      NOT NULL,
        BmiScore    DECIMAL(5,2)      NOT NULL,
        Category    NVARCHAR(30)      NOT NULL,
        RecordedAt  DATETIME2(0)      NOT NULL CONSTRAINT DF_BMI_RecordedAt DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_BMI_USERS FOREIGN KEY (UserId) REFERENCES dbo.USERS (UserId),
        CONSTRAINT CK_BMI_Weight CHECK (WeightKg > 0),
        CONSTRAINT CK_BMI_Height CHECK (HeightCm > 0),
        CONSTRAINT CK_BMI_Score CHECK (BmiScore > 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.MEAL_LOGS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.MEAL_LOGS
    (
        MealLogId         INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        UserId            INT               NOT NULL,
        FoodId            INT               NULL,
        CustomFoodName    NVARCHAR(120)     NULL,
        MealType          NVARCHAR(20)      NOT NULL,
        ServingMultiplier DECIMAL(5,2)      NOT NULL CONSTRAINT DF_MEAL_Serving DEFAULT 1.00,
        TotalCalories     INT               NOT NULL,
        ProteinGrams      DECIMAL(6,2)      NOT NULL CONSTRAINT DF_MEAL_Protein DEFAULT 0,
        CarbsGrams        DECIMAL(6,2)      NOT NULL CONSTRAINT DF_MEAL_Carbs DEFAULT 0,
        FatGrams          DECIMAL(6,2)      NOT NULL CONSTRAINT DF_MEAL_Fat DEFAULT 0,
        LogDate           DATE              NOT NULL,
        CreatedAt         DATETIME2(0)      NOT NULL CONSTRAINT DF_MEAL_CreatedAt DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_MEAL_USERS FOREIGN KEY (UserId) REFERENCES dbo.USERS (UserId),
        CONSTRAINT FK_MEAL_FOOD FOREIGN KEY (FoodId) REFERENCES dbo.FOOD_CATALOG (FoodId),
        CONSTRAINT CK_MEAL_Type CHECK (MealType IN (N'Breakfast', N'Lunch', N'Dinner', N'Snack')),
        CONSTRAINT CK_MEAL_Serving CHECK (ServingMultiplier > 0),
        CONSTRAINT CK_MEAL_Calories CHECK (TotalCalories >= 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.EXERCISE_LOGS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.EXERCISE_LOGS
    (
        ExerciseLogId      INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        UserId             INT               NOT NULL,
        ExerciseId         INT               NULL,
        CustomExerciseName NVARCHAR(120)     NULL,
        ExerciseType       NVARCHAR(30)      NOT NULL,
        DurationMinutes    INT               NOT NULL,
        CaloriesBurned     INT               NOT NULL,
        Notes              NVARCHAR(300)     NULL,
        LogDate            DATE              NOT NULL,
        CreatedAt          DATETIME2(0)      NOT NULL CONSTRAINT DF_EX_CreatedAt DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_EX_USERS FOREIGN KEY (UserId) REFERENCES dbo.USERS (UserId),
        CONSTRAINT FK_EX_CATALOG FOREIGN KEY (ExerciseId) REFERENCES dbo.EXERCISE_CATALOG (ExerciseId),
        CONSTRAINT CK_EX_Type CHECK (ExerciseType IN (N'Cardio', N'Strength', N'Flexibility')),
        CONSTRAINT CK_EX_Duration CHECK (DurationMinutes > 0),
        CONSTRAINT CK_EX_Calories CHECK (CaloriesBurned >= 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.DIET_PLANS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DIET_PLANS
    (
        DietPlanId       INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        TrainerProfileId INT               NOT NULL,
        ClientUserId     INT               NOT NULL,
        Title            NVARCHAR(120)     NOT NULL,
        TargetCalories   INT               NOT NULL,
        StartDate        DATE              NOT NULL,
        EndDate          DATE              NULL,
        Notes            NVARCHAR(500)     NULL,
        CreatedAt        DATETIME2(0)      NOT NULL CONSTRAINT DF_DIET_PLAN_CreatedAt DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_DIET_PLAN_TRAINER FOREIGN KEY (TrainerProfileId) REFERENCES dbo.TRAINER_PROFILES (TrainerProfileId),
        CONSTRAINT FK_DIET_PLAN_CLIENT FOREIGN KEY (ClientUserId) REFERENCES dbo.USERS (UserId),
        CONSTRAINT CK_DIET_PLAN_Calories CHECK (TargetCalories > 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.DIET_PLAN_ITEMS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DIET_PLAN_ITEMS
    (
        DietPlanItemId    INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        DietPlanId        INT               NOT NULL,
        MealType          NVARCHAR(20)      NOT NULL,
        FoodName          NVARCHAR(120)     NOT NULL,
        ServingMultiplier DECIMAL(5,2)      NOT NULL CONSTRAINT DF_DPI_Serving DEFAULT 1.00,
        Calories          INT               NOT NULL,

        CONSTRAINT FK_DPI_PLAN FOREIGN KEY (DietPlanId) REFERENCES dbo.DIET_PLANS (DietPlanId) ON DELETE CASCADE,
        CONSTRAINT CK_DPI_MealType CHECK (MealType IN (N'Breakfast', N'Lunch', N'Dinner', N'Snack')),
        CONSTRAINT CK_DPI_Serving CHECK (ServingMultiplier > 0),
        CONSTRAINT CK_DPI_Calories CHECK (Calories >= 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.EXERCISE_REGIMENS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.EXERCISE_REGIMENS
    (
        RegimenId        INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        TrainerProfileId INT               NOT NULL,
        ClientUserId     INT               NOT NULL,
        Title            NVARCHAR(120)     NOT NULL,
        StartDate        DATE              NOT NULL,
        EndDate          DATE              NULL,
        Notes            NVARCHAR(500)     NULL,
        CreatedAt        DATETIME2(0)      NOT NULL CONSTRAINT DF_REGIMEN_CreatedAt DEFAULT SYSUTCDATETIME(),

        CONSTRAINT FK_REGIMEN_TRAINER FOREIGN KEY (TrainerProfileId) REFERENCES dbo.TRAINER_PROFILES (TrainerProfileId),
        CONSTRAINT FK_REGIMEN_CLIENT FOREIGN KEY (ClientUserId) REFERENCES dbo.USERS (UserId)
    );
END;
GO

IF OBJECT_ID(N'dbo.EXERCISE_REGIMEN_ITEMS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.EXERCISE_REGIMEN_ITEMS
    (
        RegimenItemId   INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        RegimenId       INT               NOT NULL,
        ExerciseName    NVARCHAR(120)     NOT NULL,
        ExerciseType    NVARCHAR(30)      NOT NULL,
        Sets            INT               NOT NULL CONSTRAINT DF_ERI_Sets DEFAULT 3,
        Reps            INT               NULL,
        DurationMinutes INT               NULL,

        CONSTRAINT FK_ERI_REGIMEN FOREIGN KEY (RegimenId) REFERENCES dbo.EXERCISE_REGIMENS (RegimenId) ON DELETE CASCADE,
        CONSTRAINT CK_ERI_Type CHECK (ExerciseType IN (N'Cardio', N'Strength', N'Flexibility')),
        CONSTRAINT CK_ERI_Sets CHECK (Sets > 0)
    );
END;
GO
