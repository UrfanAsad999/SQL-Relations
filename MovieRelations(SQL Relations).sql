-- ============================================================
--  Database : MovieRelations
--  Açıqlama : Filmlər, janrlar, aktyorlar və əlaqələri üçün
--             relyasiyalı verilənlər bazası dizaynı (SQL Server)
-- ============================================================





CREATE DATABASE MovieRelations;
GO

USE MovieRelations;
GO

-- ============================================================
--  1) Genres  (Janrlar)
--     Müstəqil cədvəl - heç bir cədvələ asılı deyil
-- ============================================================
CREATE TABLE Genres
(
    Id          INT IDENTITY(1,1) NOT NULL,
    Name        NVARCHAR(100)     NOT NULL,
    Description NVARCHAR(500)     NULL,

    CONSTRAINT PK_Genres PRIMARY KEY (Id),
    CONSTRAINT UQ_Genres_Name UNIQUE (Name)
);
GO

-- ============================================================
--  2) Movies  (Filmlər)
--     Genres ilə əlaqə: ÇOX-A-BİR (Many-to-One)
--     Bir janrın çox filmi ola bilər, bir filmin bir janrı var.
-- ============================================================
CREATE TABLE Movies
(
    Id          INT IDENTITY(1,1) NOT NULL,
    Title       NVARCHAR(200)     NOT NULL,
    ReleaseYear INT               NULL,
    Rating      DECIMAL(3,1)      NULL,   -- məs: 8.5
    GenreId     INT               NOT NULL,

    CONSTRAINT PK_Movies PRIMARY KEY (Id),
    CONSTRAINT FK_Movies_Genres
        FOREIGN KEY (GenreId) REFERENCES Genres(Id)
);
GO

-- ============================================================
--  3) MovieDetails  (Film təfərrüatları)
--     Movies ilə əlaqə: BİR-Ə-BİR (One-to-One)
--     MovieId UNIQUE olduğu üçün hər filmin yalnız 1 detalı var.
-- ============================================================
CREATE TABLE MovieDetails
(
    Id              INT IDENTITY(1,1) NOT NULL,
    MovieId         INT               NOT NULL,
    Description     NVARCHAR(MAX)     NULL,
    DurationMinutes INT               NULL,
    [Language]      NVARCHAR(50)      NULL,
    Budget          DECIMAL(18,2)     NULL,

    CONSTRAINT PK_MovieDetails PRIMARY KEY (Id),
    CONSTRAINT UQ_MovieDetails_MovieId UNIQUE (MovieId),   -- 1-1 təmin edir
    CONSTRAINT FK_MovieDetails_Movies
        FOREIGN KEY (MovieId) REFERENCES Movies(Id)
);
GO

-- ============================================================
--  4) Trailers  (Treylerlər)
--     Movies ilə əlaqə: BİR-Ə-ÇOX (One-to-Many)
--     Bir filmin bir neçə treyleri ola bilər.
-- ============================================================
CREATE TABLE Trailers
(
    Id      INT IDENTITY(1,1) NOT NULL,
    MovieId INT               NOT NULL,
    Title   NVARCHAR(200)     NULL,
    Url     NVARCHAR(500)     NOT NULL,

    CONSTRAINT PK_Trailers PRIMARY KEY (Id),
    CONSTRAINT FK_Trailers_Movies
        FOREIGN KEY (MovieId) REFERENCES Movies(Id)
);
GO

-- ============================================================
--  5) Actors  (Aktyorlar)
--     Müstəqil cədvəl
-- ============================================================
CREATE TABLE Actors
(
    Id        INT IDENTITY(1,1) NOT NULL,
    FirstName NVARCHAR(100)     NOT NULL,
    LastName  NVARCHAR(100)     NOT NULL,
    BirthDate DATE              NULL,
    Country   NVARCHAR(100)     NULL,

    CONSTRAINT PK_Actors PRIMARY KEY (Id)
);
GO

-- ============================================================
--  6) MovieActors  (Bağlayıcı / Junction cədvəl)
--     Movies <-> Actors arasında ÇOX-A-ÇOX (Many-to-Many)
--     Bir film çox aktyora, bir aktyor çox filmə aid ola bilər.
-- ============================================================
CREATE TABLE MovieActors
(
    Id       INT IDENTITY(1,1) NOT NULL,
    MovieId  INT               NOT NULL,
    ActorId  INT               NOT NULL,
    RoleName NVARCHAR(150)     NULL,   -- aktyorun filmdəki rolu

    CONSTRAINT PK_MovieActors PRIMARY KEY (Id),
    CONSTRAINT FK_MovieActors_Movies
        FOREIGN KEY (MovieId) REFERENCES Movies(Id),
    CONSTRAINT FK_MovieActors_Actors
        FOREIGN KEY (ActorId) REFERENCES Actors(Id),
    -- eyni aktyor eyni filmə təkrar əlavə olunmasın
    CONSTRAINT UQ_MovieActors_Movie_Actor UNIQUE (MovieId, ActorId)
);
GO

-- ============================================================
--  ƏLAQƏLƏRİN XÜLASƏSİ
-- ------------------------------------------------------------
--  Genres   1 ----- *  Movies          (One-to-Many)
--  Movies   1 ----- 1  MovieDetails     (One-to-One)
--  Movies   1 ----- *  Trailers         (One-to-Many)
--  Movies   * ----- *  Actors           (Many-to-Many -> MovieActors)
-- ============================================================
