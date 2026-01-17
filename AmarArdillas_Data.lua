-- ============================================================
--   BASE DE DATOS (SEPARADA) 
-- ============================================================

-- Tabla Global accesible desde el otro archivo
AmarArdillasDB = {}

-- 1. IDs de Criterio (Para detectar si está completado)
AmarArdillasDB.CriteriaIDs = {
    ["Ardilla listada alpina"] = 14738, ["Campañol de gruta"] = 14739,
    ["Polilla de oasis"] = 14753, ["Serpiente de cascabel"] = 14745,
    ["Buccino masticapiedras"] = 14746, ["Pepino de mar"] = 14747,
    ["Marmota con tripa amarilla"] = 14743, ["Cachorro de zorro de Baradin"] = 14751,
    ["Pavo de las Tierras Altas"] = 14744, ["Mc Rana"] = 14754,
    ["Víbora de piedra"] = 14742, ["Gato descarado"] = 14749,
    ["Rata de muelle"] = 14750, ["Rana boreal"] = 6263, ["Pollo"] = 6264,
    ["Cangrejo de costa"] = 6265, ["Vaca"] = 6266, ["Ciervo"] = 6267,
    ["Cervato"] = 6268, ["Rana pequeña"] = 6269, ["Gacela"] = 6270,
    ["Liebre"] = 6271, ["Loro"] = 6272, ["Perro de la pradera"] = 6273,
    ["Carnero"] = 6274, ["Oveja"] = 6275, ["Ardilla"] = 6276, ["Mofeta"] = 6277,
    ["Sapo"] = 6278, ["Puerco"] = 6279, ["Rana de vapor"] = 6280, ["Gato"] = 6281,
    ["Borrego"] = 7268, ["Liebre ártica"] = 7712, ["Marmota boreal"] = 7713,
    ["Pingüino de fiordo"] = 7714, ["Pavo de fiordo"] = 7715, ["Pingüino glacial"] = 7716,
    ["Ardilla parda"] = 7717, ["Cangrejo de lava"] = 7718, ["Sapo gigante"] = 7719,
    ["Mofeta de montaña"] = 7720, ["Rana del Cabo Pillastre"] = 7721,
    ["Estornino de Sholazar"] = 7722, ["Pingüino de tundra"] = 7723,
    ["Arañita de amatista"] = 20309, ["Bandipache"] = 20310, ["Erizo nuboso"] = 20311,
    ["Víboris de coral"] = 20312, ["Rayador de agua bailarín"] = 20313,
    ["Cangrejo emperador"] = 20314, ["Civeta dorada"] = 20315, ["Polilla dorada"] = 20316,
    ["Rataespín malayo"] = 20317, ["Polilla Luyu"] = 20318, ["Cigarra de marisma"] = 20319,
    ["Mangosta"] = 20320, ["Cucaracha resistente"] = 20321, ["Nutria Sifang"] = 20322,
    ["Rana de árbol con manchas"] = 20323, ["Mosca del santuario"] = 20324, ["Ratayak"] = 20325
}

-- 2. Lista de Nombres a iterar
AmarArdillasDB.Animales = {
    "Rana boreal", "Pollo", "Ciervo", "Cervato", "Gacela", "Loro", "Carnero",
    "Cangrejo de costa", "Ardilla", "Puerco", "Perro de la pradera", "Gato",
    "Vaca", "Borrego", "Rana pequeña", "Liebre", "Oveja", "Mofeta", "Rana de vapor",
    "Sapo", "Liebre ártica", "Pingüino de fiordo", "Pingüino glacial", "Sapo gigante",
    "Mofeta de montaña", "Estornino de Sholazar", "Marmota boreal", "Pavo de fiordo",
    "Ardilla parda", "Cangrejo de lava", "Rana del Cabo Pillastre", "Pingüino de tundra",
    "Ardilla listada alpina", "Cachorro de zorro de Baradin", "Campañol de gruta",
    "Pavo de las Tierras Altas", "Mc Rana", "Polilla de oasis", "Serpiente de cascabel",
    "Víbora de piedra", "Buccino masticapiedras", "Gato descarado", "Pepino de mar",
    "Rata de muelle", "Marmota con tripa amarilla", "Arañita de amatista",
    "Erizo nuboso", "Rayador de agua bailarín", "Polilla dorada", "Rana de árbol con manchas",
    "Rataespín malayo", "Mangosta", "Mosca del santuario", "Ratayak", "Bandipache",
    "Víboris de coral", "Cangrejo emperador", "Civeta dorada", "Cucaracha resistente",
    "Nutria Sifang", "Polilla Luyu", "Cigarra de marisma"
}

-- 3. COORDENADAS POR FACCIÓN
AmarArdillasDB.RutasMapas = {
    Alliance = {
        -- WOTLK
        {n="Rana boreal", m=114, x=74.4, y=31.0}, 
        {n="Rana de vapor", m=114, x=61.6, y=45.6},
        {n="Liebre ártica", m=114, x=64.8, y=42.8}, 
        {n="Marmota boreal", m=114, x=56.6, y=39.8},
        {n="Pingüino de tundra", m=114, x=62.8, y=68.0}, 
        {n="Pollo", m=117, x=30.6, y=42.2},
        {n="Mofeta", m=117, x=40.6, y=34.0}, 
        {n="Pingüino de fiordo", m=117, x=22.0, y=53.2},
        {n="Pavo de fiordo", m=117, x=69.8, y=71.6}, 
        {n="Rana del Cabo Pillastre", m=117, x=36.2, y=79.4},
        {n="Pingüino glacial", m=118, x=66.6, y=25.6}, 
        {n="Sapo gigante", m=51, x=38.0, y=48.0},
        {n="Estornino de Sholazar", m=119, x=26.2, y=49.7}, 
        {n="Ardilla parda", m=116, x=35.0, y=58.6},

        -- CLASSIC
        {n="Ciervo", m=37, x=40.6, y=57.0}, 
        {n="Cervato", m=37, x=37.0, y=53.4},
        {n="Gato", m=37, x=44.6, y=53.6}, 
        {n="Vaca", m=37, x=42.6, y=62.8},
        {n="Rana pequeña", m=37, x=50.2, y=66.6}, 
        {n="Oveja", m=37, x=37.6, y=63.2},
        {n="Gacela", m=10, x=52.3, y=55.5}, 
        {n="Loro", m=51, x=33.8, y=52.8}, 
        {n="Sapo", m=51, x=30.2, y=44.8}, 
        {n="Cangrejo de costa", m=52, x=28.4, y=39.6}, 
        {n="Carnero", m=48, x=26.6, y=66.0}, 
        {n="Mofeta de montaña", m=56, x=31.6, y=56.8}, 
        {n="Cangrejo de lava", m=32, x=42.5, y=37.3}, 
        {n="Ardilla", m=37, x=37.0, y=61.6}, 
        {n="Puerco", m=10, x=55.8, y=40.0}, 
        {n="Perro de la pradera", m=10, x=50.0, y=46.0}, 
        {n="Borrego", m=111, x=58.8, y=21.4}, 
        {n="Liebre", m=1, x=37.2, y=27.2}, 
        {n="Mofeta", m=108, x=38.2, y=29.0}, 

        -- CATACLYSM
        {n="Ardilla listada alpina", m=83, x=58.4, y=40.2}, 
        {n="Cachorro de zorro de Baradin", m=244, x=48.8, y=40.4},
        {n="Gato descarado", m=245, x=69.2, y=33.2}, 
        {n="Rata de muelle", m=245, x=68.0, y=31.2},
        {n="Campañol de gruta", m=198, x=55.2, y=18.2}, 
        {n="Víbora de piedra", m=198, x=36.2, y=56.8},
        {n="Pavo de las Tierras Altas", m=241, x=29.8, y=31.2}, 
        {n="Serpiente de cascabel", m=241, x=68.8, y=46.2},
        {n="Marmota con tripa amarilla", m=241, x=72.6, y=65.4}, 
        {n="Mc Rana", m=249, x=57.2, y=49.8},
        {n="Polilla de oasis", m=249, x=55.0, y=35.8}, 
        {n="Buccino masticapiedras", m=205, x=54.0, y=41.6},
        {n="Pepino de mar", m=205, x=53.6, y=41.6},

        -- PANDARIA
        {n="Arañita de amatista", m=418, x=57.8, y=28.6},  -- Espesura de Krasarang
        {n="Mangosta", m=388, x=81.2, y=81.6},
        {n="Ratayak", m=388, x=83.4, y=76.4}, 
        {n="Polilla Luyu", m=418, x=24.2, y=37.6}, -- Espesura de Krasarang
        {n="Erizo nuboso", m=422, x=59.6, y=39.0}, 
        {n="Cangrejo emperador", m=422, x=36.8, y=63.2},
        {n="Cucaracha resistente", m=422, x=50.0, y=44.6}, 
        {n="Rayador de agua bailarín", m=390, x=41.8, y=48.8},
        {n="Polilla dorada", m=390, x=45.0, y=47.2}, 
        {n="Civeta dorada", m=390, x=55.6, y=58.6},
        {n="Rana de árbol con manchas", m=371, x=43.0, y=59.0}, 
        {n="Mosca del santuario", m=371, x=37.2, y=58.8},
        {n="Víboris de coral", m=371, x=66.0, y=82.6}, 
        {n="Rataespín malayo", m=376, x=77.6, y=30.4},
        {n="Bandipache", m=376, x=27.4, y=32.4}, 
        {n="Nutria Sifang", m=376, x=55.2, y=30.2},
        {n="Cigarra de marisma", m=376, x=20.0, y=46.0},

    },
    
    Horde = {
        -- POR AHORA ES UNA COPIA IDÉNTICA. 
        -- AQUÍ PUEDES CAMBIAR LAS COORDENADAS ESPECÍFICAS PARA LA HORDA SI ES NECESARIO.
        -- WOTLK
        {n="Rana boreal", m=114, x=74.4, y=31.0}, 
        {n="Rana de vapor", m=114, x=61.6, y=45.6},
        {n="Liebre ártica", m=114, x=64.8, y=42.8}, 
        {n="Marmota boreal", m=114, x=56.6, y=39.8},
        {n="Pingüino de tundra", m=114, x=62.8, y=68.0}, 
        {n="Pollo", m=117, x=30.6, y=42.2},
        {n="Mofeta", m=117, x=40.6, y=34.0}, 
        {n="Pingüino de fiordo", m=117, x=22.0, y=53.2},
        {n="Pavo de fiordo", m=117, x=69.8, y=71.6}, 
        {n="Rana del Cabo Pillastre", m=117, x=36.2, y=79.4},
        {n="Pingüino glacial", m=118, x=66.6, y=25.6}, 
        {n="Sapo gigante", m=51, x=38.0, y=48.0},
        {n="Estornino de Sholazar", m=119, x=26.2, y=49.7}, 
        {n="Ardilla parda", m=116, x=35.0, y=58.6},

        -- CLASSIC
        {n="Ciervo", m=37, x=40.6, y=57.0}, 
        {n="Cervato", m=37, x=37.0, y=53.4},
        {n="Gato", m=37, x=44.6, y=53.6}, 
        {n="Vaca", m=37, x=42.6, y=62.8},
        {n="Rana pequeña", m=37, x=50.2, y=66.6}, 
        {n="Oveja", m=37, x=37.6, y=63.2},
        {n="Gacela", m=10, x=52.3, y=55.5}, 
        {n="Loro", m=51, x=33.8, y=52.8}, 
        {n="Sapo", m=51, x=30.2, y=44.8}, 
        {n="Cangrejo de costa", m=52, x=28.4, y=39.6}, 
        {n="Carnero", m=48, x=26.6, y=66.0}, 
        {n="Mofeta de montaña", m=56, x=31.6, y=56.8}, 
        {n="Cangrejo de lava", m=32, x=42.5, y=37.3}, 
        {n="Ardilla", m=37, x=37.0, y=61.6}, 
        {n="Puerco", m=10, x=55.8, y=40.0}, 
        {n="Perro de la pradera", m=10, x=50.0, y=46.0}, 
        {n="Borrego", m=111, x=58.8, y=21.4}, 
        {n="Liebre", m=1, x=37.2, y=27.2}, 
        {n="Mofeta", m=108, x=38.2, y=29.0}, 

        -- CATACLYSM
        {n="Ardilla listada alpina", m=83, x=58.4, y=40.2}, 
        {n="Cachorro de zorro de Baradin", m=244, x=48.8, y=40.4},
        {n="Gato descarado", m=245, x=69.2, y=33.2}, 
        {n="Rata de muelle", m=245, x=68.0, y=31.2},
        {n="Campañol de gruta", m=198, x=55.2, y=18.2}, 
        {n="Víbora de piedra", m=198, x=36.2, y=56.8},
        {n="Pavo de las Tierras Altas", m=241, x=29.8, y=31.2}, 
        {n="Serpiente de cascabel", m=241, x=68.8, y=46.2},
        {n="Marmota con tripa amarilla", m=241, x=72.6, y=65.4}, 
        {n="Mc Rana", m=249, x=57.2, y=49.8},
        {n="Polilla de oasis", m=249, x=55.0, y=35.8}, 
        {n="Buccino masticapiedras", m=205, x=54.0, y=41.6},
        {n="Pepino de mar", m=205, x=53.6, y=41.6},
        

        -- PANDARIA
        {n="Arañita de amatista", m=418, x=57.8, y=28.6}, -- Espesura de Krasarang
        {n="Mangosta", m=388, x=81.2, y=81.6},
        {n="Ratayak", m=388, x=83.4, y=76.4}, 
        {n="Polilla Luyu", m=418, x=24.2, y=37.6}, -- Espesura de Krasarang
        {n="Erizo nuboso", m=422, x=59.6, y=39.0}, 
        {n="Cangrejo emperador", m=422, x=36.8, y=63.2},
        {n="Cucaracha resistente", m=422, x=50.0, y=44.6}, 
        {n="Rayador de agua bailarín", m=390, x=41.8, y=48.8},
        {n="Polilla dorada", m=390, x=45.0, y=47.2}, 
        {n="Civeta dorada", m=390, x=55.6, y=58.6},
        {n="Rana de árbol con manchas", m=371, x=43.0, y=59.0}, 
        {n="Mosca del santuario", m=371, x=37.2, y=58.8},
        {n="Víboris de coral", m=371, x=66.0, y=82.6}, 
        {n="Rataespín malayo", m=376, x=77.6, y=30.4},
        {n="Bandipache", m=376, x=27.4, y=32.4}, 
        {n="Nutria Sifang", m=376, x=55.2, y=30.2},
        {n="Cigarra de marisma", m=376, x=20.0, y=46.0},
    }
}