module CuisineBuilder

  ICON_PATH = "C:/Users/pc/Documents/SketchUp/Icons/"
  ICON_PATH_ELECT = "C:/Users/pc/Documents/SketchUp"
  $texture_default = "C:/Users/pc/Documents/SketchUp/texture/Mati_re4.jpg"
  $texture_path    = $texture_default
  $mini_toolbars = {}
  @last_direction ||= "Droite"
  @last_ferrage   ||= "Droite"
  @last_largeur
  @last_hauteur
  @last_profondeur
  # -------------------------
  # Paramètres Pièce
  # -------------------------
  $piece_data = nil  # stocke les infos de la pièce
  $CUISINE_STYLE   = nil
  $angle_ilot   = nil
  $CUISINE_POIGNEE = nil
  $deuxieme_etage = false
  $dernier_caisson_par_categorie ||= {
    "Meuble Bas" => nil,
    "Meuble Ilot" => nil,
    "Meuble Haut" => nil,
    "Armoire"    => nil,
    "Meuble Haut2" => nil
  }
  def self.precharger_tout
    UI.messagebox("⏳ Préchargement en cours...\nVeuillez patiente 3 Min")

    ElectromenagerBuilder.precharger
    PlintheBuilder.precharger
    PieceBuilder.precharger

    UI.messagebox("✅ 🚀 Tout est chargé avec succès.")
  end


  # -------------------------
  # Sauvegarde dans le modèle
  # -------------------------
  def self.save_cuisine_memory
    model = Sketchup.active_model

    # 🔹 Conversion automatique de toutes les variables
    piece_data      = convert_for_sketchup($piece_data)
    cuisine_style   = convert_for_sketchup($CUISINE_STYLE)
    angle_ilot      = convert_for_sketchup($angle_ilot)
    cuisine_poignee = convert_for_sketchup($CUISINE_POIGNEE)
    deuxieme_etage  = convert_for_sketchup($deuxieme_etage)
    dernier_caisson = convert_for_sketchup($dernier_caisson_par_categorie)

    # 🔹 Enregistrement général (pour sauvegarde complète)
    model.set_attribute("CUISINE", "piece_data", piece_data)
    model.set_attribute("CUISINE", "style", cuisine_style)
    model.set_attribute("CUISINE", "angle_ilot", angle_ilot)
    model.set_attribute("CUISINE", "poignee", cuisine_poignee)
    model.set_attribute("CUISINE", "texture_path", $texture_path)
    model.set_attribute("CUISINE", "deuxieme_etage", deuxieme_etage)
    model.set_attribute("CUISINE", "dernier_caisson_par_categorie", dernier_caisson)

    # 🔹 Enregistrement pièce par pièce (plus fiable)
    if $piece_data
      model.set_attribute("CUISINE", "largeur_piece", $piece_data[:largeur])
      model.set_attribute("CUISINE", "profondeur_piece", $piece_data[:profondeur])
      model.set_attribute("CUISINE", "hauteur_piece", $piece_data[:hauteur])
      model.set_attribute("CUISINE", "mur_porte", $piece_data[:mur_porte])
      model.set_attribute("CUISINE", "porte_l", $piece_data[:porte_l])
      model.set_attribute("CUISINE", "porte_x", $piece_data[:porte_x])
      model.set_attribute("CUISINE", "mur_fenetre", $piece_data[:mur_fenetre])
      model.set_attribute("CUISINE", "fen_l", $piece_data[:fen_l])
      model.set_attribute("CUISINE", "fen_h", $piece_data[:fen_h])
      model.set_attribute("CUISINE", "fen_x", $piece_data[:fen_x])
      model.set_attribute("CUISINE", "fen_z", $piece_data[:fen_z])
    end

    # 🔹 Affichage console
    puts "📂 piece_data : #{piece_data.inspect}"
    puts "📂 style : #{cuisine_style.inspect}"
    puts "📂 angle_ilot : #{angle_ilot.inspect}"
    puts "📂 poignee : #{cuisine_poignee.inspect}"
    puts "📂 deuxieme_etage : #{deuxieme_etage.inspect}"
    puts "📂 dernier_caisson_par_categorie : #{dernier_caisson.inspect}"

    if $piece_data
      puts "📂 largeur_piece : #{$piece_data[:largeur].inspect}"
      puts "📂 profondeur_piece : #{$piece_data[:profondeur].inspect}"
      puts "📂 hauteur_piece : #{$piece_data[:hauteur].inspect}"
      puts "📂 mur_porte : #{$piece_data[:mur_porte].inspect}"
      puts "📂 porte_l : #{$piece_data[:porte_l].inspect}"
      puts "📂 porte_x : #{$piece_data[:porte_x].inspect}"
      puts "📂 mur_fenetre : #{$piece_data[:mur_fenetre].inspect}"
      puts "📂 fen_l : #{$piece_data[:fen_l].inspect}"
      puts "📂 fen_h : #{$piece_data[:fen_h].inspect}"
      puts "📂 fen_x : #{$piece_data[:fen_x].inspect}"
      puts "📂 fen_z : #{$piece_data[:fen_z].inspect}"
    end

    puts "✅ Toutes les valeurs ont été enregistrées individuellement et globalement"
  end



  #CuisineBuilder.save_cuisine_memory
  # -------------------------
  # Chargement depuis le modèle
  # -------------------------
  def self.load_cuisine_memory
    puts "⏳ Préchargement de la cuisine en mémoire..."
    CuisineBuilder.precharger_tout
    puts "✅ Tous les éléments de la cuisine sont chargés et prêts !"
    model = Sketchup.active_model
    return unless model

    # 🔹 RÉINJECTION DES VARIABLES GLOBALES
    $piece_data      = model.get_attribute("CUISINE", "piece_data")
    $CUISINE_STYLE   = model.get_attribute("CUISINE", "style")&.to_sym
    $angle_ilot      = model.get_attribute("CUISINE", "angle_ilot")
    $CUISINE_POIGNEE = model.get_attribute("CUISINE", "poignee")&.to_sym
    $deuxieme_etage  = model.get_attribute("CUISINE", "deuxieme_etage")
    $texture_path = model.get_attribute("CUISINE", "texture_path") || $texture_default
    # 🔹 Sécurité : reconstruction pièce si le Hash principal est manquant
    if !$piece_data
      largeur_piece    = model.get_attribute("CUISINE", "largeur_piece")
      profondeur_piece = model.get_attribute("CUISINE", "profondeur_piece")
      hauteur_piece    = model.get_attribute("CUISINE", "hauteur_piece")

      if largeur_piece && profondeur_piece && hauteur_piece
        $piece_data = {
          largeur: largeur_piece,
          profondeur: profondeur_piece,
          hauteur: hauteur_piece,
          mur_porte: model.get_attribute("CUISINE", "mur_porte"),
          porte_l: model.get_attribute("CUISINE", "porte_l"),
          porte_x: model.get_attribute("CUISINE", "porte_x"),
          mur_fenetre: model.get_attribute("CUISINE", "mur_fenetre"),
          fen_l: model.get_attribute("CUISINE", "fen_l"),
          fen_h: model.get_attribute("CUISINE", "fen_h"),
          fen_x: model.get_attribute("CUISINE", "fen_x"),
          fen_z: model.get_attribute("CUISINE", "fen_z"),
          style: model.get_attribute("CUISINE", "style"),
          deuxieme_etage:model.get_attribute("CUISINE","deuxieme_etage"),
          poignee:model.get_attribute("CUISINE", "poignee")

        }
      end
    end

    puts "✅ CuisineBuilder – mémoire restaurée"
    puts "$piece_data = #{$piece_data.inspect}"
    puts "$angle_ilot  = #{$angle_ilot.inspect}"
  end


  #CuisineBuilder.load_cuisine_memory
  # -------------------------
  # Setters automatiques pour mémoire
  # -------------------------
  # 🔹 Fonction récursive pour convertir toutes les valeurs en types compatibles SketchUp
  def self.convert_for_sketchup(obj)
    case obj
    when Symbol
      obj.to_s
    when Hash
      new_hash = {}
      obj.each do |k,v|
        new_hash[k.to_s] = convert_for_sketchup(v)
      end
      new_hash
    when Array
      obj.map { |v| convert_for_sketchup(v) }
    else
      obj  # String, Integer, Float, Boolean, nil sont déjà ok
    end
  end

  def self.set_style(style)
    $CUISINE_STYLE = style.to_sym
    UI.messagebox("Style cuisine : #{$CUISINE_STYLE}")
    save_cuisine_memory
  end


  def self.set_poignee(poignee)
    $CUISINE_POIGNEE = poignee.to_sym
    UI.messagebox("Poignée : #{$CUISINE_POIGNEE}")
    save_cuisine_memory
  end

  def self.set_texture(texture_path)
    $texture_path = texture_path
    UI.messagebox("Texture définie : #{$texture_path}")
    save_cuisine_memory
  end
  def self.set_piece_data(data)
    $piece_data = data
    save_cuisine_memory
  end


  def self.set_deuxieme_etage(val)
    $deuxieme_etage = val
    save_cuisine_memory
  end

  def self.set_dernier_caisson(val)
    $dernier_caisson_par_categorie = val
    save_cuisine_memory
  end

  def self.set_dernier_caisson(val)
    $dernier_caisson_par_categorie = val
    save_cuisine_memory
  end

  DEFAULT_ANGLE_ILOT = 180
  def self.rot_ilot
    model = Sketchup.active_model
    return DEFAULT_ANGLE_ILOT unless model

    # on récupère l'angle stocké dans le modèle, sinon défaut
    angle = model.get_attribute("CUISINE", "angle_ilot", DEFAULT_ANGLE_ILOT)
    angle.to_i  # renvoie toujours un entier
  end

  def self.set_rot_ilot(angle)
    model = Sketchup.active_model
    return unless model

    angle = angle.to_i  # s'assure que c'est un entier
    model.set_attribute("CUISINE", "angle_ilot", angle)
    $angle_ilot = angle
    save_cuisine_memory
  end
  # -------------------------
  # Popup Ruby natif pour la pièce
  # -------------------------
  def self.param_piece
    model = Sketchup.active_model

    save_path = UI.savepanel("Enregistrez d'abord votre fichier SketchUp", "", "MaCuisine.skp")
    if save_path.nil? # l'utilisateur a annulé
      UI.messagebox("⚠️ Sauvegarde annulée. Vous devez enregistrer le fichier avant de continuer.")
      return false
    else
      model.save(save_path) # enregistre le fichier choisi
    end

    model.entities.clear!
    $piece_data = nil
    $CUISINE_STYLE = nil
    $CUISINE_POIGNEE = nil
    $angle_ilot = 180
    $deuxieme_etage = false
    $texture_path   = $texture_default
    prompts = [
      "Largeur pièce (mm)",
      "Profondeur pièce (mm)",
      "Hauteur pièce (mm)",
      "Mur porte (facade/gauche/droite)",
      "Largeur porte (mm)",
      "Position X porte (mm)",
      "Mur fenêtre (facade/gauche/droite)",
      "Largeur fenêtre (mm)",
      "Hauteur fenêtre (mm)",
      "Position X fenêtre (mm)",
      "Hauteur depuis sol fenêtre (mm)",
      "Style de la cuisine",
      "Deuxième étage",
      "Type poignée"
    ]
    style_defaut = model.get_attribute("CUISINE", "style")&.to_sym || "moderne"
    deuxieme_defaut = model.get_attribute("CUISINE", "deuxieme_etage") || "false"
    poignee = model.get_attribute("CUISINE", "poignee")&.to_sym || "poignee"
    defaults = [
      model.get_attribute("PIECE", "largeur", 4000),
      model.get_attribute("PIECE", "profondeur", 3000),
      model.get_attribute("PIECE", "hauteur", 2800),
      model.get_attribute("PIECE", "mur_porte", "facade"),
      model.get_attribute("PIECE", "porte_l", 900),
      model.get_attribute("PIECE", "porte_x", 500),
      model.get_attribute("PIECE", "mur_fenetre", "facade"),
      model.get_attribute("PIECE", "fen_l", 1200),
      model.get_attribute("PIECE", "fen_h", 1150),
      model.get_attribute("PIECE", "fen_x", 2000),
      model.get_attribute("PIECE", "fen_z", 1000),
      style_defaut,
      deuxieme_defaut,
      poignee
    ]

    list = ["", "","" ,"facade|gauche|droite", "", "", "facade|gauche|droite", "", "", "", "","moderne|rustique","true|false","poignee|gola|push"]

    res = UI.inputbox(prompts, defaults, list, "Paramètres de la pièce")
    hauteur_offset = 150
    return unless res

    # 🔹 Stockage DANS LE MODÈLE
    model.set_attribute("PIECE", "largeur", res[0].to_f)
    model.set_attribute("PIECE", "profondeur", res[1].to_f)
    model.set_attribute("PIECE", "hauteur", res[2].to_f + hauteur_offset.to_f)
    model.set_attribute("PIECE", "mur_porte", res[3])
    model.set_attribute("PIECE", "porte_l", res[4].to_f)
    model.set_attribute("PIECE", "porte_x", res[5].to_f)
    model.set_attribute("PIECE", "mur_fenetre", res[6])
    model.set_attribute("PIECE", "fen_l", res[7].to_f)
    model.set_attribute("PIECE", "fen_h", res[8].to_f)
    model.set_attribute("PIECE", "fen_x", res[9].to_f)
    model.set_attribute("PIECE", "fen_z", res[10].to_f)
    model.set_attribute("CUISINE", "style", res[11])
    model.set_attribute("CUISINE", "deuxieme_etage",res[12])
    model.set_attribute("CUISINE", "poignee",res[13])
    # 🔹 Stockage GLOBAL pour blocage création caisson
    $piece_data = {
      largeur: res[0].to_f.mm,
      profondeur: res[1].to_f.mm,
      hauteur:   res[2].to_f.mm+ hauteur_offset.to_f.mm,
      mur_porte: res[3],
      porte_l: res[4].to_f.mm,
      porte_x: res[5].to_f.mm,
      mur_fenetre: res[6],
      fen_l: res[7].to_f.mm,
      fen_h: res[8].to_f.mm,
      fen_x: res[9].to_f.mm,
      fen_z: res[10].to_f.mm,
      style: res[11].to_sym,
      deuxieme_etage:res[12],
      poignee: res[13]
    }
    $CUISINE_STYLE = res[11].to_sym
    $deuxieme_etage=res[12].downcase
    $CUISINE_POIGNEE = res[13].downcase.to_sym
    # 🔹 Optionnel : recréer la pièce
    piece = piece_options
    PieceManager.creer(piece)
    CuisineBuilder.save_cuisine_memory
    UI.messagebox(
      "✅ Pièce configurée !\n\n" \
        "📏 #{res[0]} × #{res[1]} × #{res[2].to_i + hauteur_offset} mm\n" \
        "🎨 Style : #{res[11].capitalize}\n" \
        "🏢 2ᵉ étage : #{res[12].capitalize}\n" \
        "🚪 Poignée : #{res[13].capitalize}",
      MB_OK | MB_ICONINFORMATION
    )

  end


  # -------------------------
  # Pièce
  # -------------------------
  def self.piece_options
    model = Sketchup.active_model

    largeur = model.get_attribute("PIECE", "largeur")
    profondeur = model.get_attribute("PIECE", "profondeur")

    return nil if largeur.nil? || profondeur.nil?

    {
      largeur: largeur.mm,
      profondeur: profondeur.mm,
      hauteur: model.get_attribute("PIECE", "hauteur").mm,
      mur_porte: model.get_attribute("PIECE", "mur_porte").to_sym,
      porte_l: model.get_attribute("PIECE", "porte_l").mm,
      porte_x: model.get_attribute("PIECE", "porte_x").mm,
      mur_fenetre: model.get_attribute("PIECE", "mur_fenetre").to_sym,
      fen_l: model.get_attribute("PIECE", "fen_l").mm,
      fen_h: model.get_attribute("PIECE", "fen_h").mm,
      fen_x: model.get_attribute("PIECE", "fen_x").mm,
      fen_z: model.get_attribute("PIECE", "fen_z").mm
    }
  end

  def self.cuisine_options
    {
      style:   $CUISINE_STYLE,
      poignee: $CUISINE_POIGNEE
    }
  end

  # -------------------------
  # Dimensions meubles
  # -------------------------
  MEUBLES_BAS = {
    "lave_vaisselle" => [650.mm, 720.mm, 570.mm],
    "lave_linge" => [650.mm, 720.mm, 570.mm],
    "1P" => [500.mm, 720.mm, 570.mm],
    "2P" => [800.mm, 720.mm, 570.mm],
    "bas_angle_G" => [900.mm, 720.mm, 570.mm],
    "bas_angle_D" => [900.mm, 720.mm, 570.mm],
    "bas_evier" => [900.mm, 720.mm, 570.mm],
    "bas_four" => [600.mm, 720.mm, 570.mm],
    "porte_bouteille" => [250.mm, 720.mm, 570.mm],
    "porte_pain" => [300.mm, 720.mm, 570.mm],
    "2T1C" => [800.mm, 720.mm, 570.mm],
    "3T" => [800.mm, 720.mm, 570.mm],
    "2C" => [600.mm, 720.mm, 570.mm],
    "1P1T" => [450.mm, 720.mm, 570.mm],
    "2P1T" => [800.mm, 720.mm, 570.mm],
    "Niche_B" => [300.mm, 720.mm, 570.mm],
    "joue_finition_bas" => [18.mm, 720.mm, 570.mm],
    "fileur_bas" => [60.mm, 720.mm, 570.mm]
  }
  MEUBLES_ILOT = {
    "lave_vaisselleI" => [650.mm, 720.mm, 570.mm],
    "lave_lingeI" => [650.mm, 720.mm, 570.mm],
    "1PI" => [500.mm, 720.mm, 570.mm],
    "2PI" => [800.mm, 720.mm, 570.mm],
    "bas_angle_GI" => [900.mm, 720.mm, 570.mm],
    "bas_angle_DI" => [900.mm, 720.mm, 570.mm],
    "bas_evierI" => [900.mm, 720.mm, 570.mm],
    "bas_fourI" => [600.mm, 720.mm, 570.mm],
    "porte_bouteilleI" => [250.mm, 720.mm, 570.mm],
    "porte_painI" => [300.mm, 720.mm, 570.mm],
    "2T1CI" => [800.mm, 720.mm, 570.mm],
    "3TI" => [800.mm, 720.mm, 570.mm],
    "2CI" => [600.mm, 720.mm, 570.mm],
    "1P1TI" => [450.mm, 720.mm, 570.mm],
    "2P1TI" => [800.mm, 720.mm, 570.mm],
    "Niche_BI" => [300.mm, 720.mm, 570.mm],
    "joue_finition_basI" => [18.mm, 720.mm, 570.mm],
    "joue_finition_basAR_I" => [600.mm, 720.mm, 18.mm],
    "fileur_basI" => [60.mm, 720.mm, 570.mm]
  }
  MEUBLES_HAUT = {
    "1H" => [400.mm, 720.mm, 320.mm],
    "2H" => [800.mm, 720.mm, 320.mm],
    "1PR1PR"=> [650.mm, 720.mm, 320.mm],
    "1PR1PRV"=> [650.mm, 720.mm, 320.mm],
    "1PRAL1PRAL"=> [650.mm, 720.mm, 320.mm],
    "1PR1PRAL"=> [650.mm, 720.mm, 320.mm],
    "1HAL" => [400.mm, 720.mm, 320.mm],
    "2HAL" => [800.mm, 720.mm, 320.mm],
    "1HV" => [400.mm, 720.mm, 320.mm],
    "2HV" => [800.mm, 720.mm, 320.mm],
    "1HVG" => [400.mm, 1120.mm, 320.mm],
    "2HVG" => [800.mm, 1120.mm, 320.mm],
    "1HVG4" => [400.mm, 1120.mm, 320.mm],
    "2HVG4" => [800.mm, 1120.mm, 320.mm],
    "1HVG4D" => [400.mm, 1120.mm, 320.mm],
    "2HVG4D" => [800.mm, 1120.mm, 320.mm],#ou 820
    "Haut_ref" => [1000.mm, 360.mm, 580.mm],
    "haut_angle_G" => [900.mm, 720.mm, 320.mm],
    "haut_angle_D" => [900.mm, 720.mm, 320.mm],
    "h_angle_D1PR1PR" => [1050.mm, 720.mm, 320.mm],
    "h_angle_G1PR1PR" => [1050.mm, 720.mm, 320.mm],
    "h_angle_D1PR1PRV" => [1050.mm, 720.mm, 320.mm],
    "h_angle_G1PR1PRV" => [1050.mm, 720.mm, 320.mm],
    "Niche_H" => [300.mm, 720.mm, 320.mm],
    "1Hhotte" => [650.mm, 570.mm, 320.mm],
    "2Hhotte" => [950.mm, 570.mm, 320.mm],
    "hotte decorative"=> [950.mm, 1000.mm, 400.mm],
    "Hotte Classique" => [950.mm, 1070.mm, 540.mm],
    "coin_cafe" => [800.mm, 1350.mm, 600.mm],
    "joue_finition_haut" => [18.mm, 720.mm, 320.mm],
    "joue_finition_ref" => [18.mm, 360.mm, 580.mm],
    "fileur_haut" => [60.mm, 720.mm, 320.mm],
    "fileur_haut_ref" => [60.mm, 360.mm, 580.mm]
  }
  ARMOIRES = {
    "Armoire rangement" => [600.mm, 2070.mm, 580.mm],
    "Armoire rangement P"=> [600.mm, 2070.mm, 580.mm],
    "Armoire rangement 2P3T"=> [800.mm, 2070.mm, 580.mm],
    "Armoire rangement 2T" => [600.mm, 2070.mm, 580.mm],
    "Armoire rangement 2P" => [800.mm, 2070.mm, 580.mm],
    "Armoire vitree"    => [600.mm, 2070.mm, 580.mm],
    "Armoire accessoire" => [400.mm, 2070.mm, 580.mm],
    "Armoire four" => [600.mm, 2070.mm, 580.mm],
    "Armoire four 2T" => [600.mm, 2070.mm, 580.mm],
    "Armoire four 2P" => [600.mm, 2070.mm, 580.mm],
    "Armoire four+micro" => [600.mm, 2070.mm, 580.mm],
    "Armoire four+micro 2T" => [600.mm, 2070.mm, 580.mm],
    "Armoire four+micro 2P" => [600.mm, 2070.mm, 580.mm],
    "Armoire four+micro 2P3T"=> [800.mm, 2070.mm, 580.mm],
    "Armoire four+micro 2P2T"=> [800.mm, 2070.mm, 580.mm],
    "colonne niche" => [350.mm, 2070.mm, 580.mm],
    "Armoire angle_G" => [1150.mm, 2070.mm, 580.mm],
    "Armoire angle_D" => [1150.mm, 2070.mm, 580.mm],
    "Armoire angle_GB" => [1150.mm, 2070.mm, 580.mm],
    "Armoire angle_DB" => [1150.mm, 2070.mm, 580.mm],
    "joue_finition_armoire_G" => [18.mm, 2070.mm, 580.mm],
    "joue_finition_armoire_P" => [18.mm, 1320.mm, 580.mm],
    "fileur_ar" => [60.mm, 2070.mm, 580.mm]
  }
  MEUBLES_HAUT_2 = {
    "d1H" => [650.mm, 400.mm, 580.mm],
    "d2H" => [1300.mm, 400.mm, 580.mm],
    "d3H" => [1800.mm, 400.mm, 580.mm],
    "d1HAL" => [650.mm, 400.mm, 580.mm],
    "d2HAL" => [1300.mm, 400.mm, 580.mm],
    "d3HAL" => [1800.mm, 400.mm, 580.mm],
    "d1HV" => [650.mm, 400.mm, 580.mm],
    "d2HV" => [1300.mm, 400.mm, 580.mm],
    "dhaut_angle_G" => [1150.mm, 400.mm, 580.mm],
    "dhaut_angle_D" => [1150.mm, 400.mm, 580.mm],
    "dhaut_angle_GAl" => [1150.mm, 400.mm, 580.mm],
    "dhaut_angle_DAl" => [1150.mm, 400.mm, 580.mm],
    "d1HVP" => [400.mm, 400.mm, 320.mm],
    "d2HVP" => [800.mm, 400.mm, 320.mm],
    "d1HP" =>  [400.mm, 400.mm, 320.mm],
    "d2HP" =>  [800.mm, 400.mm, 320.mm],
    "d2HP_angle_G" => [900.mm, 400.mm, 320.mm],
    "d2HP_angle_D" => [900.mm, 400.mm, 320.mm],
    "d2HP_angle_DAL" => [900.mm, 400.mm, 320.mm],
    "d2HP_angle_GAL" => [900.mm, 400.mm, 320.mm],
    "dNiche_H" => [300.mm, 400.mm, 580.mm],
    "djoue_finition_haut_2" => [18.mm, 400.mm, 580.mm],
    "dfileur_haut_2" => [60.mm, 400.mm, 580.mm]
  }
  # -------------------------
  # Créer meuble avec popup
  # -------------------------
  def self.creer_meuble_popup(categorie, subtype, dims_default=[500.mm,720.mm,570.mm])

    # ─────────────────────────────────────────────
    # Initialisation des mémoires
    # ─────────────────────────────────────────────
    @last_values_by_type ||= {}
    @last_altitude_by_famille ||= {}
    @last_direction ||= "Droite"

    if $piece_data.nil?
      UI.messagebox("⚠️ Veuillez définir la pièce avant d’ajouter un meuble.")
      return nil
    end

    piece = $piece_data
    options = cuisine_options

    if options[:style].nil? || options[:poignee].nil?
      UI.messagebox("⚠️ Veuillez choisir le STYLE et la POIGNÉE avant d’ajouter un meuble.")
      return nil
    end

    categorie_norm = categorie.to_s.strip.downcase
    type_norm      = subtype.to_s.strip.downcase

    # ─────────────────────────────────────────────
    # Altitude par défaut selon famille
    # ─────────────────────────────────────────────
    altitude_defaut =
      case categorie_norm
      when "meuble bas", "armoire", "meuble_ilot"
        150
      when "meuble haut"
        1500
      when "meuble haut2"
        2220
      else
        150
      end

    # ─────────────────────────────────────────────
    # Ajustements spécifiques PRIORITAIRES
    # ─────────────────────────────────────────────
    force_altitude = false

    if type_norm == "joue_finition_armoire_p"
      altitude_defaut = 900
      force_altitude = true
    end

    if ["1hhotte", "2hhotte"].include?(type_norm)
      altitude_defaut = $deuxieme_etage ? 1630 : 1650
      force_altitude = true
    end

    if ["haut_ref", "fileur_haut_ref", "joue_finition_ref"].include?(type_norm)
      altitude_defaut = 1860
      force_altitude = true
    end

    if type_norm == "coin_cafe"
      altitude_defaut = 870
      force_altitude = true
    end

    hotte_types = ["1hhotte", "haut_ref", "2hhotte", "coin_cafe", "fileur_haut_ref", "joue_finition_ref"]
    if categorie_norm == "meuble haut" && !hotte_types.include?(type_norm)
      altitude_defaut = $deuxieme_etage ? 1480 : 1500
    end

    # ─────────────────────────────────────────────
    # Récupération mémoire avec priorité aux cas spéciaux
    # ─────────────────────────────────────────────
    last_type_values = @last_values_by_type[subtype] || {}
    last_altitude = @last_altitude_by_famille[categorie]

    altitude_finale =
      if force_altitude
        altitude_defaut
      else
        last_altitude || altitude_defaut
      end

    prompts = [
      "Largeur (mm)",
      "Hauteur (mm)",
      "Profondeur (mm)",
      "Direction",
      "Ferrage",
      "Altitude (mm)"
    ]

    defaults = [
      last_type_values[:largeur]     || dims_default[0].to_f / 1.mm,
      last_type_values[:hauteur]     || dims_default[1].to_f / 1.mm,
      last_type_values[:profondeur]  || dims_default[2].to_f / 1.mm,
      @last_direction,
      last_type_values[:ferrage]     || "Centree",
      altitude_finale
    ]

    list = [
      "", "", "",
      "Droite|Gauche",
      "Centree|Droite|Gauche",
      ""
    ]

    res = UI.inputbox(prompts, defaults, list, "#{categorie} #{subtype}")
    return unless res
    @last_direction = res[3]
    # ─────────────────────────────────────────────
    # Mémorisation par TYPE
    # ─────────────────────────────────────────────
    @last_values_by_type[subtype] = {
      largeur:     res[0],
      hauteur:     res[1],
      profondeur:  res[2],
      direction:   res[3],
      ferrage:     res[4]
    }

    # ─────────────────────────────────────────────
    # Mémorisation altitude par FAMILLE
    # (on ne mémorise pas si altitude forcée)
    # ─────────────────────────────────────────────
    unless force_altitude
      @last_altitude_by_famille[categorie] = res[5]
    end

    # ─────────────────────────────────────────────
    # Retour des données
    # ─────────────────────────────────────────────
    {
      famille: categorie,
      subtype: subtype,
      largeur: res[0].to_f.mm,
      hauteur: res[1].to_f.mm,
      profondeur: res[2].to_f.mm,
      direction: res[3].downcase.to_sym,
      ferrage: res[4].downcase.to_sym,
      altitude: res[5].to_f.mm,
      style: options[:style],
      poignee: options[:poignee],
      largeur_cuisine: piece[:largeur],
      profondeur_cuisine: piece[:profondeur]
    }

  end
  def self.reset_meuble_memoires
    @last_values_by_type = {}
    @last_altitude_by_famille = {}
    UI.messagebox("✅ Les valeurs par défaut ont été réinitialisées.")
  end


  # -------------------------
  # Créer toutes les mini-toolbars une fois
  # -------------------------
  def self.init_mini_toolbars
    # ----------------- Meuble Bas -----------------
    tb_bas = UI::Toolbar.new("Meuble Bas Types")
    MEUBLES_BAS.each do |subtype, dims|
      cmd = UI::Command.new(subtype) do
        data = creer_meuble_popup("Meuble Bas", subtype, dims)
        PlacementManager.ajouter_caisson_depuis_popup(data) if data
      end
      cmd.tooltip = "Meuble Bas #{subtype}"

      # Icône spécifique générée
      icon_file = subtype.gsub(" ", "_") + ".png"
      icon_path = ICON_PATH + icon_file
      if File.exist?(icon_path)
        cmd.small_icon = icon_path
        cmd.large_icon = icon_path
      else
        cmd.small_icon = ICON_PATH + "meuble_bas.png"
        cmd.large_icon = ICON_PATH + "meuble_bas.png"
      end

      tb_bas.add_item(cmd)
    end
    $mini_toolbars["Meuble Bas"] = tb_bas

    # ----------------- Meuble ILOT -----------------
    tb_ilot = UI::Toolbar.new("Meuble Ilot")
    MEUBLES_ILOT.each do |subtype, dims|
      cmd = UI::Command.new(subtype) do
        data = creer_meuble_popup("Meuble Ilot", subtype, dims)
        PlacementManager.ajouter_caisson_depuis_popup(data) if data
      end
      cmd.tooltip = "Meuble Ilot #{subtype}"

      # Icône spécifique générée
      icon_file = subtype.gsub(" ", "_") + ".png"
      icon_path = ICON_PATH + icon_file
      if File.exist?(icon_path)
        cmd.small_icon = icon_path
        cmd.large_icon = icon_path
      else
        cmd.small_icon = ICON_PATH + "ilot.png"
        cmd.large_icon = ICON_PATH + "ilot.png"
      end

      tb_ilot.add_item(cmd)
    end
    $mini_toolbars["Meuble Ilot"] = tb_ilot

    # ----------------- Meuble Haut -----------------
    tb_haut = UI::Toolbar.new("Meuble Haut")
    MEUBLES_HAUT.each do |subtype, dims|
      cmd = UI::Command.new(subtype) do
        data = creer_meuble_popup("Meuble Haut", subtype, dims)
        PlacementManager.ajouter_caisson_depuis_popup(data) if data
      end
      cmd.tooltip = "Meuble Haut #{subtype}"

      icon_file = subtype.gsub(" ", "_") + ".png"
      icon_path = ICON_PATH + icon_file
      if File.exist?(icon_path)
        cmd.small_icon = icon_path
        cmd.large_icon = icon_path
      else
        cmd.small_icon = ICON_PATH + "meuble_haut.png"
        cmd.large_icon = ICON_PATH + "meuble_haut.png"
      end

      tb_haut.add_item(cmd)
    end
    $mini_toolbars["Meuble Haut"] = tb_haut

    # ----------------- Armoire -----------------
    tb_armoire = UI::Toolbar.new("Armoire")
    ARMOIRES.each do |subtype, dims|
      cmd = UI::Command.new(subtype) do
        data = creer_meuble_popup("Armoire", subtype, dims)
        PlacementManager.ajouter_caisson_depuis_popup(data) if data
      end
      cmd.tooltip = "Armoire #{subtype}"

      icon_file = subtype.gsub(" ", "_") + ".png"
      icon_path = ICON_PATH + icon_file
      if File.exist?(icon_path)
        cmd.small_icon = icon_path
        cmd.large_icon = icon_path
      else
        cmd.small_icon = ICON_PATH + "armoire.png"
        cmd.large_icon = ICON_PATH + "armoire.png"
      end

      tb_armoire.add_item(cmd)
    end
    $mini_toolbars["Armoire"] = tb_armoire

    # ----------------- Meuble Haut2 -----------------
    tb_haut2 = UI::Toolbar.new("Meuble Haut2")
    MEUBLES_HAUT_2.each do |subtype, dims|
      cmd = UI::Command.new(subtype) do
        data = creer_meuble_popup("Meuble Haut2", subtype, dims)
        PlacementManager.ajouter_caisson_depuis_popup(data) if data
      end
      cmd.tooltip = "Meuble Haut2 #{subtype}"

      icon_file = subtype.gsub(" ", "_") + ".png"
      icon_path = ICON_PATH + icon_file
      if File.exist?(icon_path)
        cmd.small_icon = icon_path
        cmd.large_icon = icon_path
      else
        cmd.small_icon = ICON_PATH + "meuble_haut2.png"
        cmd.large_icon = ICON_PATH + "meuble_haut2.png"
      end

      tb_haut2.add_item(cmd)
    end
    $mini_toolbars["Meuble Haut2"] = tb_haut2
  end


  # -------------------------
  # Afficher mini-toolbar et cacher les autres
  # -------------------------
  def self.show_mini_toolbar(categorie)
    $mini_toolbars.each do |name, tb|
      if name == categorie
        tb.show
      else
        tb.hide
      end
    end
  end

  def self.toggle_deuxieme_etage
    $deuxieme_etage = !$deuxieme_etage   # inverse true / false
    save_cuisine_memory

    if $deuxieme_etage
      UI.messagebox("2ème étage : ACTIVÉ")
    else
      UI.messagebox("2ème étage : DÉSACTIVÉ")
    end
  end


  # -------------------------
  # Toolbar principale
  # -------------------------
  def self.creer_toolbar
    init_mini_toolbars # créer mini-toolbars

    toolbar = UI::Toolbar.new("Cuisine Builder")
    # ----------------- Pièce -----------------
    cmd_piece = UI::Command.new("Pièce") { param_piece }
    cmd_piece.tooltip = "Paramètres de la pièce"
    cmd_piece.small_icon = ICON_PATH + "piece.png"
    cmd_piece.large_icon = ICON_PATH + "piece.png"
    toolbar.add_item(cmd_piece)
    toolbar.add_separator
    # ----------------- Style -----------------
    [["Moderne", :moderne, "moderne.png"], ["Rustique", :rustique, "rustique.png"]].each do |label, value, icon|
      cmd = UI::Command.new(label) { CuisineBuilder.set_style(value) }
      cmd.tooltip = "Style #{label}"
      cmd.small_icon = ICON_PATH + icon
      cmd.large_icon = ICON_PATH + icon
      toolbar.add_item(cmd)
    end
    toolbar.add_separator

    # ----------------- Poignée / Gola / Push -----------------
    [["Poignée", :poignee, "poignee.png"], ["Gola", :gola, "gola.png"], ["Push", :push, "push.png"]].each do |label, value, icon|
      cmd = UI::Command.new(label) { CuisineBuilder.set_poignee(value) }
      cmd.tooltip = label
      cmd.small_icon = ICON_PATH + icon
      cmd.large_icon = ICON_PATH + icon
      toolbar.add_item(cmd)
    end
    toolbar.add_separator
    # ----------------- 2etage----------------- -----------------
    cmd_2etage = UI::Command.new("2eme étage") {
      CuisineBuilder.toggle_deuxieme_etage
    }

    cmd_2etage.tooltip = "2eme étage meuble haut"
    cmd_2etage.small_icon = ICON_PATH + "2etage.png"
    cmd_2etage.large_icon = ICON_PATH + "2etage.png"

    toolbar.add_item(cmd_2etage)
    toolbar.add_separator
    # ----------------- Mini-toolbars meubles -----------------
    [
      ["Meuble Bas", "meuble_bas.png"],
      ["Meuble Haut", "meuble_haut.png"],
      ["Armoire", "armoire.png"],
      ["Meuble Haut2", "meuble_haut2.png"],
      ["Meuble Ilot", "ilot.png"]
    ].each do |label, icon|
      cmd = UI::Command.new(label) { show_mini_toolbar(label) }
      cmd.tooltip = label
      cmd.small_icon = ICON_PATH + icon
      cmd.large_icon = ICON_PATH + icon
      toolbar.add_item(cmd)
    end
    # ----------------- reset  -----------------
    cmd_reset = UI::Command.new("reset") {
      CuisineBuilder.reset_meuble_memoires
    }
    cmd_reset.tooltip = "initialiser valeurs par defaut"
    cmd_reset.small_icon = ICON_PATH + "reset.png"
    cmd_reset.large_icon = ICON_PATH + "reset.png"
    toolbar.add_item(cmd_reset)

    # ----------------- rot ilot -----------------

    [
      ["Angle 0",  0,  "0.png"],
      ["Angle 90", 90, "90.png"],
      ["Angle -90",-90,"_90.png"],
      ["Angle -90",180,"180.png"],
    ].each do |label, value, icon|

      cmd = UI::Command.new(label) {
        CuisineBuilder.set_rot_ilot(value)
      }

      cmd.tooltip    = label
      cmd.small_icon = File.join(ICON_PATH, icon)
      cmd.large_icon = File.join(ICON_PATH, icon)

      # ✅ capture de value via variable locale
      val = value
      def cmd.state
        CuisineBuilder.rot_ilot == @__val ?
          UI::Command::STATE_CHECKED :
          UI::Command::STATE_UNCHECKED
      end
      cmd.instance_variable_set(:@__val, val)

      toolbar.add_item(cmd)
    end

    toolbar.add_separator

    # ----------------- Plinthe ----------------------------------
    cmd_plinthe_plan = UI::Command.new("Plinthe + Plan") {
      if Sketchup.active_model.selection.empty?
        UI.messagebox("Sélectionnez au moins un caisson")
      else
        PlintheBuilder.creer(:X)
      end
    }
    cmd_plinthe_plan.tooltip = "Créer plinthe + plan de travail"
    cmd_plinthe_plan.small_icon = ICON_PATH + "plinthe_plan.png"
    cmd_plinthe_plan.large_icon = ICON_PATH + "plinthe_plan.png"
    toolbar.add_item(cmd_plinthe_plan)

    # ----------------- Plinthe Ilot--------------------------------
    cmd_plinthe_plan = UI::Command.new("Plinthe + Plan") {
      if Sketchup.active_model.selection.empty?
        UI.messagebox("Sélectionnez au moins un caisson")
      else
        PlintheBuilder.creer_plan_ilot
      end
    }
    cmd_plinthe_plan.tooltip = "Créer plinthe + plan de travail"
    cmd_plinthe_plan.small_icon = ICON_PATH + "plinthe_plan.png"
    cmd_plinthe_plan.large_icon = ICON_PATH + "plinthe_plan.png"
    toolbar.add_item(cmd_plinthe_plan)
    # joue et fileur-----------------------------------------
    cmd_fileur_joue = UI::Command.new("Fileur + Joue") {
      if Sketchup.active_model.selection.empty?
        UI.messagebox("Sélectionnez au moins un caisson")
      else
        Joue_fileurBuilder.creer(:X)
      end
    }
    cmd_fileur_joue.tooltip = "Créer fileur et joue de finition"
    cmd_fileur_joue.small_icon = ICON_PATH + "joue.png"
    cmd_fileur_joue.large_icon = ICON_PATH + "joue.png"
    toolbar.add_item(cmd_fileur_joue)

    toolbar.add_separator

    # ----------------- Electroménager -----------------
    cmd_electro = UI::Command.new("Electroménager") { ElectromenagerBuilder.creer_electromenager }
    cmd_electro.tooltip = "Créer électroménager"
    cmd_electro.small_icon = ICON_PATH + "electromenager.png"
    cmd_electro.large_icon = ICON_PATH + "electromenager.png"
    toolbar.add_item(cmd_electro)

    cmd_plaque = UI::Command.new("Plaque gaz") { ElectromenagerBuilder.placer_plaque_sur_selection }
    cmd_plaque.tooltip = "Placer plaque à gaz sur caisson sélectionné"
    cmd_plaque.small_icon = ICON_PATH + "plaquegaz.png"
    cmd_plaque.large_icon = ICON_PATH + "plaquegaz.png"
    toolbar.add_item(cmd_plaque)

    # ----------------- verre et assiette  -----------------
    toolbar.add_separator
    cmd_va = UI::Command.new("Verre assiette") { ElectromenagerBuilder.placer_verres_assiettes_sur_selection }
    cmd_va.tooltip = "Placer Verre assiette sur caisson sélectionné"
    cmd_va.small_icon = ICON_PATH + "glass.png"
    cmd_va.large_icon = ICON_PATH + "glass.png"
    toolbar.add_item(cmd_va)

    toolbar.add_separator

    # ----------------- lustre -----------------
    toolbar.add_separator
    cmd_lust = UI::Command.new("Lustre") { ElectromenagerBuilder.placer_lustre }
    cmd_lust.tooltip = "Placer Lustre"
    cmd_lust.small_icon = ICON_PATH + "lustre_class.png"
    cmd_lust.large_icon = ICON_PATH + "lustre_class.png"
    toolbar.add_item(cmd_lust)

    toolbar.add_separator

    # ----------------- vase -----------------
    toolbar.add_separator
    cmd_vase = UI::Command.new("Vase") { ElectromenagerBuilder.placer_vase }
    cmd_vase.tooltip = "Placer vase"
    cmd_vase.small_icon = ICON_PATH + "vase.png"
    cmd_vase.large_icon = ICON_PATH + "vase.png"
    toolbar.add_item(cmd_vase)

    # ----------------- deco3 -----------------
    cmd_dec = UI::Command.new("Decor") { ElectromenagerBuilder.placer_deco3 }
    cmd_dec.tooltip = "Placer decor "
    cmd_dec.small_icon = ICON_PATH + "decor.png"
    cmd_dec.large_icon = ICON_PATH + "decor.png"
    toolbar.add_item(cmd_dec)

    toolbar.add_separator

    # ----------------- couleur -----------------
    toolbar.add_separator
    cmd_col = UI::Command.new("Couleur") { StyleApplier.colorer_caissons_selectionnes }
    cmd_col.tooltip = "Modifier la couleur"
    cmd_col.small_icon = ICON_PATH + "color.png"
    cmd_col.large_icon = ICON_PATH + "color.png"
    toolbar.add_item(cmd_col)

    # ----------------- texture -----------------
    toolbar.add_separator
    cmd_txt = UI::Command.new("Texture") { StyleApplier.texturer_caissons }
    cmd_txt.tooltip = "changer texture"
    cmd_txt.small_icon = ICON_PATH + "texture.png"
    cmd_txt.large_icon = ICON_PATH + "texture.png"
    toolbar.add_item(cmd_txt)

    toolbar.add_separator

    # ----------------- Prix Total -----------------
    cmd_prix_total = UI::Command.new("Prix Total") { Recapcaissons.tous_les_caissons_ui(
      afficher_message: true,
      export_html: false
    ) }
    cmd_prix_total.tooltip = "Afficher le prix total"
    cmd_prix_total.small_icon = ICON_PATH + "prix.png"
    cmd_prix_total.large_icon = ICON_PATH + "prix.png"
    toolbar.add_item(cmd_prix_total)
    # ----------------- fiche technique -----------------
    cmd_fiche = UI::Command.new("Fiche") { Recapcaissons.tous_les_caissons_ui(
      afficher_message: true,
      export_html: true
    ) }
    cmd_fiche.tooltip = "création de fiche technique"
    cmd_fiche.small_icon = ICON_PATH + "fiche_technique.png"
    cmd_fiche.large_icon = ICON_PATH + "fiche_technique.png"
    toolbar.add_item(cmd_fiche)

    # ----------------- Afficher la toolbar -----------------
    toolbar.show


  end

  class CaissonSelectionObserver < Sketchup::SelectionObserver
    def onSelectionBulkChange(selection)
      return if selection.empty?

      e = selection.first
      return unless e.is_a?(Sketchup::Group)
      return unless e.valid?

      famille = e.get_attribute("CAISSON", "famille")
      type    = e.get_attribute("CAISSON", "type")
      l       = e.get_attribute("CAISSON", "largeur")
      h       = e.get_attribute("CAISSON", "hauteur")
      p       = e.get_attribute("CAISSON", "profondeur")

      return unless famille && type

      Sketchup.set_status_text(
        "🧱 Caisson | #{famille} | #{type} | L:#{l} H:#{h} P:#{p}",
        SB_PROMPT
      )
    end
  end
end
###################***************ajouter piece porte fenetre ##############################################
#*********************************************************************************************************#
class PieceBuilder
  EPAISSEUR_MUR = 150.mm
  BASE = "C:/Users/pc/Documents/SketchUp/portes_fenetres/".freeze

  FILES = {
    petite: "fenetre1.skp",
    grande: "fenetre2.skp",
    porte: "porte1.skp"
  }.freeze
  # Crée la pièce complète avec 3 rectangles extrudés
  def self.creer_piece(largeur:, profondeur:, hauteur:)
    model = Sketchup.active_model
    return unless model
    materials = model.materials
    # ─────────────────────────────
    # SOL → Carrelage
    # ─────────────────────────────
    mat_sol = materials["carrelage"]
    unless mat_sol
      mat_sol = materials.add("carrelage")
      mat_sol.color = Sketchup::Color.new(220, 220, 220) # gris clair
    end

    # ─────────────────────────────
    # MURS + TOIT → même couleur
    # ─────────────────────────────
    mat_mur = materials["mur"]
    unless mat_mur
      mat_mur = materials.add("mur")
      mat_mur.color = Sketchup::Color.new(245, 245, 245) # blanc cassé
    end

    model.start_operation("Créer pièce", true)

    piece = model.active_entities.add_group
    ents = piece.entities
    # ────────────────
    # toit (épaisseur négative vers l'intérieur)
    pts = [
      Geom::Point3d.new(-150.mm, 770.mm, hauteur),
      Geom::Point3d.new(largeur+150.mm, 770.mm, hauteur),
      Geom::Point3d.new(largeur+150.mm, 620.mm - profondeur, hauteur),
      Geom::Point3d.new(-150.mm, 620.mm - profondeur, hauteur)
    ]
    face = ents.add_face(pts)
    face.material = mat_mur
    face.back_material = mat_mur
    face.pushpull(-150.mm)
    # ────────────────
    # socle (épaisseur négative vers l'intérieur)
    pts = [
      Geom::Point3d.new(-150.mm, 770.mm, 0.1.mm),
      Geom::Point3d.new(largeur+150.mm, 770.mm, 0.1.mm),
      Geom::Point3d.new(largeur+150.mm, 620.mm - profondeur, 0.1.mm),
      Geom::Point3d.new(-150.mm, 620.mm - profondeur, 0.1.mm)
    ]
    face = ents.add_face(pts)
    face.material = mat_sol
    face.back_material = mat_sol
    face.pushpull(10.mm)

    # ────────────────
    # Mur gauche (épaisseur négative vers l'intérieur)
    pts = [
      Geom::Point3d.new(-EPAISSEUR_MUR, 770.mm, 0),
      Geom::Point3d.new(0.mm, 770.mm, 0),
      Geom::Point3d.new(0.mm, 620.mm - profondeur, 0),
      Geom::Point3d.new(-EPAISSEUR_MUR, 620.mm - profondeur, 0)
    ]
    face = ents.add_face(pts)
    face.material = mat_mur
    face.back_material = mat_mur
    face.pushpull(-hauteur)

    # ────────────────
    # Mur façade (épaisseur négative vers l'intérieur)
    pts = [
      Geom::Point3d.new(0.mm, 770.mm, 0),
      Geom::Point3d.new(largeur, 770.mm, 0),
      Geom::Point3d.new(largeur, 620.mm, 0),
      Geom::Point3d.new(0.mm, 620.mm, 0)
    ]

    face = ents.add_face(pts)
    face.material = mat_mur
    face.back_material = mat_mur
    face.pushpull(-hauteur)

    # ────────────────
    # Mur droit (épaisseur positive vers l'intérieur)
    pts = [
      Geom::Point3d.new(largeur, 770.mm, 0),
      Geom::Point3d.new(largeur + EPAISSEUR_MUR, 770.mm, 0),
      Geom::Point3d.new(largeur + EPAISSEUR_MUR, 620.mm - profondeur, 0),
      Geom::Point3d.new(largeur, 620.mm - profondeur, 0)
    ]
    face = ents.add_face(pts)
    face.material = mat_mur
    face.back_material = mat_mur
    face.pushpull(-hauteur)

    model.commit_operation
    piece
  end

  # ──────────────
  # importer  une fenetre
  # ──────────────
  def self.importer_fenetre(piece, mur:, x:, z:, largeur:, hauteur:)
    model = Sketchup.active_model
    ents  = piece.entities
    return unless ents

    # ──────────────
    # Choix du modèle selon la largeur
    # ──────────────
    largeur_mm = largeur.to_l.to_mm


    def_name = largeur_mm < 800 ? "fenetre1" : "fenetre2"
    definition = model.definitions[def_name]

    unless definition
      UI.messagebox("❌ Fenêtre non préchargée : #{def_name}")
      return
    end

    # ──────────────
    # Importer le composant
    # ──────────────
    instance = ents.add_instance(definition, IDENTITY)

    # ──────────────
    # Calcul de l’échelle correcte
    # ──────────────
    bb = instance.definition.bounds
    fen_l_def = bb.width
    fen_h_def = bb.max.z - bb.min.z
    return instance if fen_l_def == 0 || fen_h_def == 0

    sx = largeur.to_l / fen_l_def
    sz = hauteur.to_l / fen_h_def

    tr_scale = Geom::Transformation.scaling(ORIGIN, sx, 1, sz)
    instance.transform!(tr_scale)

    # Corriger Z si besoin
    if bb.min.z != 0
      tr_z = Geom::Transformation.translation(
        Geom::Vector3d.new(0, 0, -bb.min.z * sz)
      )
      instance.transform!(tr_z)
    end

    # ──────────────
    # Positionnement selon le mur
    # ──────────────
    y_mur = 620.mm
    ep = PieceBuilder::EPAISSEUR_MUR

    case mur
    when :facade
      tr = Geom::Transformation.translation(
        Geom::Point3d.new(x, y_mur - 1.mm, z)
      )

    when :gauche
      instance.transform!(Geom::Transformation.rotation(ORIGIN, Z_AXIS, 90.degrees))
      tr = Geom::Transformation.translation(
        Geom::Vector3d.new(0, y_mur - x - largeur, z)
      )

    when :droite
      instance.transform!(Geom::Transformation.rotation(ORIGIN, Z_AXIS, -90.degrees))
      x0 = piece.bounds.width - ep
      tr = Geom::Transformation.translation(
        Geom::Vector3d.new(x0 - ep, y_mur - x, z)
      )

    else
      UI.messagebox("Mur inconnu : #{mur}")
      return
    end

    instance.transform!(tr)
    instance.name = largeur_mm < 800 ? "Fenêtre F1" : "Fenêtre F2"
    instance
  end

  # ──────────────
  # importer  la porte
  # ──────────────

  def self.importer_porte(piece, mur:, x:, z:, largeur:, hauteur:)
    model = Sketchup.active_model
    ents  = piece.entities
    return unless ents

    # ──────────────
    # Chemin vers la porte
    # ──────────────
    definition = model.definitions["porte1"]
    unless definition
      UI.messagebox("❌ Porte non préchargée : porte1")
      return
    end

    # ──────────────
    # Importer le composant
    # ──────────────
    instance = ents.add_instance(definition, IDENTITY)

    # ──────────────
    # Calcul de l’échelle correcte
    # ──────────────
    bb = instance.definition.bounds
    porte_l_def = bb.width
    porte_h_def = bb.max.z - bb.min.z
    return instance if porte_l_def == 0 || porte_h_def == 0

    sx = largeur.to_l / porte_l_def
    sz = hauteur.to_l / porte_h_def

    tr_scale = Geom::Transformation.scaling(ORIGIN, sx, 1, sz)
    instance.transform!(tr_scale)

    # Ajuster Z si le bas n’est pas à Z=0
    if bb.min.z != 0
      tr_z = Geom::Transformation.translation(Geom::Vector3d.new(0, 0, -bb.min.z * sz))
      instance.transform!(tr_z)
    end

    # ──────────────
    # Positionner selon le mur
    # ──────────────
    y_mur = 620.mm
    ep = PieceBuilder::EPAISSEUR_MUR

    case mur
    when :facade
      pos = Geom::Point3d.new(x, y_mur - 1.mm, z)
      tr = Geom::Transformation.translation(pos)

    when :gauche
      rot = Geom::Transformation.rotation(ORIGIN, Z_AXIS, 90.degrees)
      instance.transform!(rot)
      pos = Geom::Vector3d.new(-ep/2+78.mm, y_mur - x - largeur, z)
      tr = Geom::Transformation.translation(pos)

    when :droite
      rot = Geom::Transformation.rotation(ORIGIN, Z_AXIS, -90.degrees)
      instance.transform!(rot)
      x0 = piece.bounds.width - ep
      pos = Geom::Vector3d.new(x0-ep/2-78.mm, y_mur - x , z)
      tr = Geom::Transformation.translation(pos)

    else
      UI.messagebox("Mur inconnu : #{mur}")
      return
    end

    instance.transform!(tr)
    instance.name = "Porte P1"
    instance
  end


  # ─────────────────────────────────────────────
  # Ajouter ouverture (porte / fenêtre) qui perce le mur
  # ─────────────────────────────────────────────
  def self.ajouter_ouverture(piece, mur:, x:, z:, largeur:, hauteur:)
    ents = piece.entities
    return unless ents
    return if [x, z, largeur, hauteur].any?(&:nil?)

    # Convertir en Length
    x = x.to_l
    z = z.to_l
    largeur = largeur.to_l
    hauteur = hauteur.to_l
    epaisseur_mur=150.mm
    y_mur = 620.mm
    pts = case mur
          when :facade
            # Mur façade Y = 620.mm (épaisseur vers l'intérieur négative)

            [
              Geom::Point3d.new(x, y_mur, z),
              Geom::Point3d.new(x + largeur, y_mur, z),
              Geom::Point3d.new(x + largeur, y_mur, z + hauteur),
              Geom::Point3d.new(x, y_mur, z + hauteur)
            ]
          when :gauche
            # Mur gauche X = 0 (épaisseur vers l'intérieur négative)
            x0 = 0
            [
              Geom::Point3d.new(x0, y_mur-x, z),
              Geom::Point3d.new(x0, y_mur-x-largeur, z),
              Geom::Point3d.new(x0, y_mur-x-largeur, z + hauteur),
              Geom::Point3d.new(x0, y_mur-x, z + hauteur)
            ]
          when :droite
            # Mur droit X = largeur pièce
            x0 = piece.bounds.width-2*epaisseur_mur
            [
              Geom::Point3d.new(x0, y_mur-x, z),
              Geom::Point3d.new(x0, y_mur-x-largeur, z),
              Geom::Point3d.new(x0, y_mur-x-largeur, z + hauteur),
              Geom::Point3d.new(x0, y_mur-x, z + hauteur)
            ]
          else
            UI.messagebox("Mur inconnu : #{mur}")
            return
          end

    # Créer la face et pushpull à travers le mur
    face = ents.add_face(pts)
    if face
      if mur == :droite
        face.pushpull(EPAISSEUR_MUR) # vers l'intérieur du mur droit
      else
        face.pushpull(-EPAISSEUR_MUR)  # vers l'intérieur des autres murs
      end
    end
  end
  # demarrage de sketchup
  def self.precharger
    model = Sketchup.active_model
    return unless model

    defs = model.definitions
    puts "⏳ Préchargement des éléments pièce..."

    FILES.each do |nom, fichier|
      path = File.join(BASE, fichier)
      def_name = File.basename(fichier, ".skp")

      if !File.exist?(path)
        puts "❌ Fichier introuvable : #{path}"
        next
      end

      if defs[def_name]
        puts "ℹ️ #{def_name} déjà chargé"
      else
        begin
          defs.load(path)
          puts "✅ #{def_name} chargé"
        rescue => e
          puts "⚠️ Erreur chargement #{def_name} : #{e.message}"
        end
      end
    end

    puts "✅ Préchargement pièce terminé"
  end


end


class PieceManager
  def self.creer (data)
    piece = PieceBuilder.creer_piece(
      largeur: data[:largeur],
      profondeur: data[:profondeur],
      hauteur: data[:hauteur]
    )

    # Ajouter la porte
    PieceBuilder.ajouter_ouverture(
      piece,
      mur: data[:mur_porte],
      x: data[:porte_x],
      z: 10.mm,
      largeur: data[:porte_l],
      hauteur: 2100.mm
    )

    # Ajouter la fenêtre
    PieceBuilder.ajouter_ouverture(
      piece,
      mur: data[:mur_fenetre],
      x: data[:fen_x],
      z: data[:fen_z],
      largeur: data[:fen_l],
      hauteur: data[:fen_h]
    )
    PieceBuilder.importer_fenetre(
      piece,
      mur: data[:mur_fenetre],
      x: data[:fen_x],
      z: data[:fen_z],
      largeur: data[:fen_l],
      hauteur: data[:fen_h]
    )

    PieceBuilder.importer_porte(
      piece,
      mur: data[:mur_porte],
      x: data[:porte_x],
      z: 10.mm,
      largeur: data[:porte_l],
      hauteur: 2100.mm
    )

    $piece_group = piece   # ← RELATION
    piece
    PieceBuilder.importer_sol(piece)
  end
end
#*********************************************************************************************************
# *****************************caisson des cuisine *******************************************************
# 🔹 Prix par type de caisson
PRIX_CAISSON = {
  "1P" =>                        { moderne: 260, rustique: 280 },
  "2P" =>                        { moderne: 355, rustique: 375 },
  "1P1T" =>                      { moderne: 290, rustique: 310 },
  "2P1T" =>                      { moderne: 385, rustique: 405 },
  "bas_angle_G" =>               { moderne: 377, rustique: 397 },
  "bas_angle_D" =>               { moderne: 377, rustique: 397 },
  "bas_evier"=>                  { moderne: 373, rustique: 393 },
  "bas_four"=>                   { moderne: 330, rustique: 350 },
  "porte_bouteille"=>            { moderne: 460, rustique: 480 },
  "porte_pain"=>                 { moderne: 470, rustique: 490 },
  "2T1C"=>                       { moderne: 730, rustique: 750 },
  "3T"=>                         { moderne: 730, rustique: 750 },
  "2C"=>                         { moderne: 650, rustique: 650 },
  "Niche_B"=>                    { moderne: 330, rustique: 330 },
  "joue_finition_bas"=>          { moderne: 260, rustique: 290 },
  "fileur_bas"=>                 { moderne: 15, rustique: 35 },
  #element bas ilot********************************************************
  "1PI" =>                        { moderne: 260, rustique: 280 },
  "2PI" =>                        { moderne: 355, rustique: 375 },
  "1P1TI" =>                      { moderne: 290, rustique: 310 },
  "2P1TI" =>                      { moderne: 385, rustique: 405 },
  "bas_angle_GI" =>               { moderne: 377, rustique: 397 },
  "bas_angle_DI" =>               { moderne: 377, rustique: 397 },
  "bas_evierI"=>                  { moderne: 373, rustique: 393 },
  "bas_fourI"=>                   { moderne: 330, rustique: 350 },
  "porte_bouteilleI"=>            { moderne: 460, rustique: 480 },
  "porte_painI"=>                 { moderne: 470, rustique: 490 },
  "2T1CI"=>                       { moderne: 730, rustique: 750 },
  "3TI"=>                         { moderne: 730, rustique: 750 },
  "2CI"=>                         { moderne: 650, rustique: 650 },
  "Niche_BI"=>                    { moderne: 330, rustique: 330 },
  "joue_finition_basI"=>          { moderne: 260, rustique: 290 },
  "fileur_basI"=>                 { moderne: 15, rustique: 35 },
  # element haut***********************************************************
  "1H"=>                         { moderne: 222, rustique: 242 },
  "2H"=>                         { moderne: 280, rustique: 300 },
  "1Hhotte"=>                    { moderne: 224, rustique: 244 },
  "2Hhotte"=>                    { moderne: 282, rustique: 302 },
  "Hotte Classique"=>            { moderne: 340, rustique: 360 },
  "Haut_ref"=>                   { moderne: 360, rustique: 380 },
  "1HAL"=>                       { moderne: 325, rustique: 345 },
  "2HAL"=>                       { moderne: 380, rustique: 400 },
  "1HV"=>                        { moderne: 240, rustique: 260 },
  "2HV"=>                        { moderne: 300, rustique: 320 },
  "1HVG"=>                       { moderne: 260, rustique: 280 },
  "2HVG"=>                       { moderne: 320, rustique: 340 },
  "1HVG4"=>                      { moderne: 260, rustique: 280 },
  "2HVG4"=>                      { moderne: 320, rustique: 340 },
  "1HVG4D"=>                     { moderne: 260, rustique: 280 },
  "2HVG4D"=>                     { moderne: 320, rustique: 340 },
  "1PR1PR"=>                     { moderne: 330, rustique: 350 },
  "1PR1PRV"=>                    { moderne: 350, rustique: 370 },
  "1PRAL1PRAL"=>                 { moderne: 500, rustique: 520 },
  "1PR1PRAL"=>                   { moderne: 425, rustique: 445 },
  "haut_angle_G"=>               { moderne: 290, rustique: 310 },
  "haut_angle_D"=>               { moderne: 290, rustique: 310 },
  "h_angle_D1PR1PR"=>            { moderne: 365, rustique: 385 },
  "h_angle_G1PR1PR"=>            { moderne: 365, rustique: 385 },
  "h_angle_D1PR1PRV"=>           { moderne: 385, rustique: 405 },
  "h_angle_G1PR1PRV"=>           { moderne: 385, rustique: 405 },
  "Niche_H"=>                    { moderne: 240, rustique: 260 },
  "joue_finition_haut"=>         { moderne: 35, rustique: 55   },
  "fileur_haut"=>                { moderne: 15, rustique: 35   },
  "fileur_haut_ref" =>           { moderne: 15, rustique: 35   },
  "joue_finition_ref" =>           { moderne: 15, rustique: 35   },
  "coin_cafe"  =>                { moderne: 850, rustique: 950 },
  # armoire*************************************************************
  "Armoire rangement" =>         { moderne: 695, rustique: 715 },
  "Armoire vitree"  =>           { moderne: 945, rustique: 965 },
  "Armoire rangement 2P3T" =>    { moderne: 1180,rustique: 1200},
  "Armoire four+micro 2P3T" =>   { moderne:1180, rustique: 1200},
  "Armoire four+micro 2P2T" =>   { moderne:1180, rustique: 1200},
  "Armoire rangement P" =>       { moderne: 1060, rustique:1080},
  "Armoire four" =>              { moderne: 695, rustique: 715 },
  "Armoire four+micro" =>        { moderne: 695, rustique: 715 },
  "Armoire accessoire" =>        { moderne: 1450, rustique:1470},
  "Armoire rangement 2T" =>      { moderne: 940, rustique: 960 },
  "Armoire four 2T" =>           { moderne: 940, rustique: 960 },
  "Armoire four+micro 2T" =>     { moderne: 940, rustique: 960 },
  "Armoire rangement 2P"=>       { moderne: 1060, rustique:1080},
  "Armoire four 2P" =>           { moderne: 1060, rustique:1080},
  "Armoire four+micro 2P"=>      { moderne: 1060, rustique:1080},
  "Armoire angle_G" =>           { moderne: 1060, rustique:1080},
  "Armoire angle_D" =>           { moderne: 1060, rustique:1080},
  "Armoire angle_GB" =>          { moderne: 1060, rustique:1080},
  "Armoire angle_DB" =>          { moderne: 1060, rustique:1080},
  "colonne niche" =>             { moderne: 540, rustique: 560 },
  "joue_finition_armoire_G" =>   { moderne: 120, rustique: 140 },
  "joue_finition_armoire_P" =>   { moderne: 97, rustique:  117 },
  "fileur_ar" =>                 { moderne: 50, rustique:   70 },
  # element haut 2 eme *************************************************
  "d1H" =>                       { moderne: 360, rustique: 380 },
  "d2H" =>                       { moderne: 560, rustique: 580 },
  "d3H" =>                       { moderne: 840, rustique: 870 },
  "d1HAL" =>                     { moderne: 460, rustique: 480 },
  "d2HAL" =>                     { moderne: 660, rustique: 680 },
  "d3HAL" =>                     { moderne: 990, rustique: 1020 },
  "d1HV" =>                      { moderne: 380, rustique: 400 },
  "d2HV" =>                      { moderne: 580, rustique: 600 },
  "d1HVP"=>                      { moderne: 240, rustique: 260 },
  "d2HVP"=>                      { moderne: 300, rustique: 320 },
  "d1HP"=>                       { moderne: 222, rustique: 242 },
  "d2HP"=>                       { moderne: 280, rustique: 300 },
  "d2HP_angle_G"=>               { moderne: 290, rustique: 310 },
  "d2HP_angle_D"=>               { moderne: 290, rustique: 310 },
  "d2HP_angle_GAL"=>             { moderne: 360, rustique: 380 },
  "d2HP_angle_DAL"=>             { moderne: 360, rustique: 380 },
  "dhaut_angle_G" =>             { moderne: 395, rustique: 415 },
  "dhaut_angle_D" =>             { moderne: 395, rustique: 415 },
  "dhaut_angle_GAl" =>           { moderne: 465, rustique: 485 },
  "dhaut_angle_DAl" =>           { moderne: 465, rustique: 485 },
  "dNiche_H"      =>             { moderne: 300, rustique: 320 },
  "djoue_finition_haut_2" =>     { moderne: 45 , rustique: 65  },
  "dfileur_haut_2" =>            { moderne: 15 , rustique: 35  }
}


# 🔹 Pièces exactes par type de caisson
PIECES_PAR_TYPE = {
  #elements bas
  "lave_linge"=> [:socle,:joue_g,:joue_d,:bande_AV,:bande_AR],
  "lave_vaisselle"=> [:socle,:joue_g,:joue_d,:bande_AV,:bande_AR],
  "1P" => [:socle,  :joue_g, :joue_d,:fond, :bande_AV, :bande_AR , :etagere ,:porte],
  "2P" => [:socle,  :joue_g, :joue_d,:fond, :bande_AV, :bande_AR, :etagere,:porte1 ,:porte2],
  "1P1T" => [:socle,  :joue_g, :joue_d,:fond, :bande_AV, :bande_AR, :etagere,:porte,:T],
  "2P1T" => [:socle,  :joue_g, :joue_d,:fond, :bande_AV, :bande_AR, :etagere,:porte1 ,:porte2,:T],
  "bas_evier" => [:socle_ev , :joue_g, :joue_d , :bande_AV, :bande_AR,:bande_B,:porte1 ,:porte2],
  "bas_angle_G" => [:socle, :joue_g, :joue_d, :fond, :bande_AV, :bande_AR, :PF,:bande_L,:ext,:porteAGB,:corn1,:corn2],
  "bas_angle_D" => [:socle, :joue_g, :joue_d, :fond, :bande_AV, :bande_AR, :PF,:bande_L,:ext,:porteADB,:corn1,:corn2],
  "bas_four" => [:socle,  :joue_g, :joue_d,:fond, :bande_AV, :bande_AR, :etagere,:facade],
  "porte_bouteille" => [:socle,  :joue_g, :joue_d,:fond, :bande_AV, :bande_AR,:porte],
  "porte_pain" => [:socle,  :joue_g, :joue_d,:fond, :bande_AV, :bande_AR,:porte],
  "2T1C" => [:socle,  :joue_g, :joue_d,:fond, :bande_AV, :bande_AR,:T1,:T2,:C],
  "3T" => [:socle,  :joue_g, :joue_d,:fond, :bande_AV, :bande_AR,:T1,:T2,:T3],
  "2C" => [:socle,  :joue_g, :joue_d,:fond, :bande_AV, :bande_AR,:C1,:C2],
  "Niche_B"=> [:soclen, :toitn,:joue_gn, :joue_dn,:fondn,:etagere1n,:etagere2n],
  "joue_finition_bas" => [:joue_finition_bas],
  "fileur_bas" => [:fileur_bas],
  #element ilot***************************************************************************
  "lave_lingeI"=> [:socle,:joue_g,:joue_d,:bande_AV,:bande_AR],
  "lave_vaisselleI"=> [:socle,:joue_g,:joue_d,:bande_AV,:bande_AR],
  "1PI" => [:socle,  :joue_g, :joue_d,:fond, :bande_AV, :bande_AR , :etagere ,:porte],
  "2PI" => [:socle,  :joue_g, :joue_d,:fond, :bande_AV, :bande_AR, :etagere,:porte1 ,:porte2],
  "1P1TI" => [:socle,  :joue_g, :joue_d,:fond, :bande_AV, :bande_AR, :etagere,:porte,:T],
  "2P1TI" => [:socle,  :joue_g, :joue_d,:fond, :bande_AV, :bande_AR, :etagere,:porte1 ,:porte2,:T],
  "bas_evierI" => [:socle_ev , :joue_g, :joue_d , :bande_AV, :bande_AR,:bande_B,:porte1 ,:porte2],
  "bas_angle_GI" => [:socle, :joue_g, :joue_d, :fond, :bande_AV, :bande_AR, :PF,:bande_L,:ext,:porteAGB,:corn1,:corn2],
  "bas_angle_DI" => [:socle, :joue_g, :joue_d, :fond, :bande_AV, :bande_AR, :PF,:bande_L,:ext,:porteADB,:corn1,:corn2],
  "bas_fourI" => [:socle,  :joue_g, :joue_d,:fond, :bande_AV, :bande_AR, :etagere,:facade],
  "porte_bouteilleI" => [:socle,  :joue_g, :joue_d,:fond, :bande_AV, :bande_AR,:porte],
  "porte_painI" => [:socle,  :joue_g, :joue_d,:fond, :bande_AV, :bande_AR,:porte],
  "2T1CI" => [:socle,  :joue_g, :joue_d,:fond, :bande_AV, :bande_AR,:T1,:T2,:C],
  "3TI" => [:socle,  :joue_g, :joue_d,:fond, :bande_AV, :bande_AR,:T1,:T2,:T3],
  "2CI" => [:socle,  :joue_g, :joue_d,:fond, :bande_AV, :bande_AR,:C1,:C2],
  "Niche_BI"=> [:soclen, :toitn,:joue_gn, :joue_dn,:fondn,:etagere1n,:etagere2n],
  "joue_finition_basI" => [:joue_finition_bas],
  "fileur_basI" => [:fileur_bas],

  #elements haut************************************************************
  "1H" => [:socle,  :joue_g, :joue_d,:fond, :Toit, :etagere,:porte],
  "2H" => [:socle,  :joue_g, :joue_d,:fond, :Toit, :etagere,:porte1,:porte2],
  "1Hhotte" => [:socle,  :joue_g, :joue_d,:fond, :Toit,:porte],
  "2Hhotte"=> [:socle,  :joue_g, :joue_d,:fond, :Toit,:porte1,:porte2],
  "Haut_ref"=> [:socle,  :joue_g, :joue_d,:fond, :Toit,:porte],
  "hotte decorative"=> [:socle,  :joue_g, :joue_d,:Toit],
  "Hotte Classique"=> [:joue_gh, :joue_dh,:bande_deco_F,:bande_deco_C,:bande_deco_C,:bande_fix1,:bande_fix2,:porte1,:porte2],
  "1HAL" => [:socle,  :joue_g, :joue_d,:fond,:Toit, :etagere,:porteAL],
  "2HAL" => [:socle,  :joue_g, :joue_d,:fond,:Toit, :etagere,:porteAL1,:porteAL2],
  "1HV" => [:socle,  :joue_g, :joue_d,:fond,:Toit, :etagere,:porteV],
  "2HV" => [:socle,  :joue_g, :joue_d,:fond,:Toit, :etagere,:porteV1,:porteV2],
  "1HVG" => [:socle,  :joue_g, :joue_d,:fond,:Toit, :etagere1,:etagere2,:porteV],
  "2HVG" => [:socle,  :joue_g, :joue_d,:fond,:Toit, :etagere1,:etagere2,:porteV1,:porteV2],
  "1HVG4" => [:socle,  :joue_g, :joue_d,:fond,:Toit, :etagere1,:etagere2,:porteV],
  "2HVG4" => [:socle,  :joue_g, :joue_d,:fond,:Toit, :etagere1,:etagere2,:porteV1,:porteV2],
  "1HVG4D" => [:socle,  :joue_g, :joue_d,:fond,:Toit, :etagere1,:etagere2,:porteV],
  "2HVG4D" => [:socle,  :joue_g, :joue_d,:fond,:Toit, :etagere1,:etagere2,:porteV1,:porteV2],
  "1PR1PR" => [:socle,  :joue_g, :joue_d,:fond,:Toit, :separteur,:bande_sep,:portePR1,:portePR2],
  "1PR1PRV" => [:socle,  :joue_g, :joue_d,:fond, :Toit, :separteur,:bande_sep,:portePR1,:portePRV2],
  "1PRAL1PRAL"=> [:socle,:joue_g, :joue_d,:fond,:Toit,:separteur,:bande_sep,:porteAL,:porteAL],
  "1PR1PRAL"=> [:socle,:joue_g,:joue_d,:fond,:Toit,:separteur,:bande_sep,:portePR1,:porteAL],
  "haut_angle_G" => [:socle,  :joue_g, :joue_d,:fond,:Toit,:etagere,:PF,:bande_L,:porteAGH,:corn1,:corn2],
  "haut_angle_D" => [:socle,  :joue_g, :joue_d,:fond,:Toit,:etagere,:PF,:bande_L,:porteADH,:corn1,:corn2],
  "h_angle_D1PR1PR" => [:socle,  :joue_g, :joue_d,:fond,:Toit,:separteur,:PF1,:PF2,:bande_L,:bande_sep,:porteAPR1,:porteAPR2,:corn1,:corn2],
  "h_angle_G1PR1PR" => [:socle,  :joue_g, :joue_d,:fond,:Toit,:separteur,:PF1,:PF2,:bande_L,:bande_sep,:porteAPR1,:porteAPR2,:corn1,:corn2],
  "h_angle_D1PR1PRV" => [:socle,  :joue_g, :joue_d,:fond,:Toit,:separteur,:PF1,:PF2,:bande_L,:bande_sep,:porteAPR1,:porteAPRV2,:corn1,:corn2],
  "h_angle_G1PR1PRV" => [:socle,  :joue_g, :joue_d,:fond,:Toit,:separteur,:PF1,:PF2,:bande_L,:bande_sep,:porteAPR1,:porteAPRV2,:corn1,:corn2],
  "Niche_H"=> [:soclen, :toitn,:joue_gn, :joue_dn,:fondn,:etagere1n,:etagere2n],
  "joue_finition_haut"=> [:joue_finition_haut],
  "joue_finition_ref"=> [:joue_finition_ref],
  "fileur_haut"=> [:fileur_haut],
  "fileur_haut_ref" => [:fileur_haut_ref],
  "coin_cafe" => [:socle_coin_cafe,:toit_coin_cafe,:joue_coin_cafe_g,:joue_coin_cafe_d,:fond_coin_cafe,:etagere_coin_cafe1,:etagere_coin_cafe2,:etagere_coin_cafe3,:etagere_coin_cafe4,:sepv_coin_cafe1,:sepv_coin_cafe2,:sepv_coin_cafe3,:sepv_coin_cafe4,:sepv_coin_cafe5],

  #elements 2 eme etage******************************************************************
  "d1H" =>   [:socle,  :joue_g, :joue_d,:fond, :Toit,:porte],
  "d2H" =>   [:socle,  :joue_g, :joue_d,:fond, :Toit,:porte1 ,:porte2],
  "d3H" =>   [:socle,  :joue_g, :joue_d,:sepV1,:sepV2,:fond, :Toit,:porte1dh ,:porte2dh,:porte3dh],
  "d1HAL" => [:socle,  :joue_g, :joue_d,:fond,:Toit,:porteAL],
  "d2HAL" => [:socle,  :joue_g, :joue_d,:fond,:Toit,:porteAL1,:porteAL2],
  "d3HAL" => [:socle,  :joue_g, :joue_d,:sepV1,:sepV2,:fond,:Toit,:porteALd1,:porteALd2,:porteALd3],
  "d1HV" =>  [:socle,  :joue_g, :joue_d,:fond,:Toit,:porteV],
  "d2HV" =>  [:socle,  :joue_g, :joue_d,:fond,:Toit,:porteV1,:porteV2],
  "d1HVP"=>  [:socle,  :joue_g, :joue_d,:fond,:Toit,:porteV],
  "d2HVP"=>  [:socle,  :joue_g, :joue_d,:fond,:Toit,:porteV1,:porteV2],
  "d1HP"=>   [:socle,  :joue_g, :joue_d,:fond, :Toit,:porte],
  "d2HP"=>   [:socle,  :joue_g, :joue_d,:fond, :Toit,:porte1 ,:porte2],
  "d2HP_angle_G" => [:socle,  :joue_g, :joue_d,:fond,:Toit ,:PFp,:bande_L,:porteAGH,:corn1,:corn2],
  "d2HP_angle_D" => [:socle,  :joue_g, :joue_d,:fond,:Toit ,:PFp,:bande_L,:porteADH,:corn1,:corn2],
  "d2HP_angle_GAL" => [:socle,  :joue_g, :joue_d,:fond,:Toit ,:PFp,:bande_L,:porteAGHAL,:corn1,:corn2],
  "d2HP_angle_DAL" => [:socle,  :joue_g, :joue_d,:fond,:Toit ,:PFp,:bande_L,:porteADHAL,:corn1,:corn2],
  "dhaut_angle_G" => [:socle,  :joue_g, :joue_d,:fond,:Toit,:PF,:bande_L,:porteAGB,:corn1,:corn2],
  "dhaut_angle_D" => [:socle,  :joue_g, :joue_d,:fond,:Toit,:PF,:bande_L,:porteADB,:corn1,:corn2],
  "dhaut_angle_GAl" => [:socle,  :joue_g, :joue_d,:fond,:Toit,:PF,:bande_L,:porteAGBAL,:corn1,:corn2],
  "dhaut_angle_DAl" => [:socle,  :joue_g, :joue_d,:fond,:Toit,:PF,:bande_L,:porteADBAL,:corn1,:corn2],
  "dNiche_H" => [:soclen, :Toitn,:joue_gn, :joue_dn,:fondn],
  "djoue_finition_haut_2" => [:joue_finition_haut_2],
  "dfileur_haut_2" => [:fileur_haut_2],

  #armoire
  "Armoire rangement" => [:socle, :joue_g, :joue_d, :fond, :Toit, :etagere1, :etagere2, :etagere3, :separteur1,:porte1 ,:porte2],
  "Armoire vitree"    => [:socle, :joue_g, :joue_d, :fond, :Toit, :etagere1, :etagere2, :etagere3, :separteur1,:porteV],
  "Armoire rangement P"=> [:socle, :joue_g, :joue_d, :fond, :Toit, :etagere1, :etagere2, :etagere3, :separteur1,:porte],
  "Armoire rangement 2P3T"=> [:socle, :joue_g, :joue_d, :fond, :Toit, :etagere1, :etagere2, :etagere3, :separteur1,:porte1 ,:porte2,:T1,:T2,:T3],
  "Armoire four+micro 2P3T"=> [:socle, :joue_g, :joue_d, :fond, :Toit, :etagere1, :etagere2, :etagere3, :separteur1,:porte1 ,:porte2,:T1,:T2],
  "Armoire four+micro 2P2T"=> [:socle, :joue_g, :joue_d, :fond, :Toit, :etagere1, :etagere2, :etagere3, :separteur1,:porte1 ,:porte2,:T1,:T2,:T3],
  "Armoire four" => [:socle, :joue_g, :joue_d, :fond_bas,:fond_haut_f, :Toit, :etagere1, :etagere3, :separteur1, :separteur2,:porte1 ,:porte2],
  "Armoire four+micro" => [:socle, :joue_g, :joue_d, :fond_bas,:fond_haut, :Toit, :etagere1, :separteur1, :separteur2 , :separteur3,:porte1 ,:porte2],
  "Armoire accessoire" => [:socle, :joue_g, :joue_d, :fond, :Toit ,:porte],
  "Armoire rangement 2T" => [:socle, :joue_g, :joue_d, :fond, :Toit, :etagere2, :etagere3, :separteur1,:porte,:T1,:T2],
  "Armoire four 2T" => [:socle, :joue_g, :joue_d, :fond_bas,:fond_haut_f, :Toit, :etagere3, :separteur1,:porte,:T1,:T2],
  "Armoire four+micro 2T" => [:socle, :joue_g, :joue_d, :fond_bas,:fond_haut, :Toit, :separteur1, :separteur2, :separteur3,:porte,:T1,:T2],
  "Armoire rangement 2P" => [:socle, :joue_g, :joue_d, :fond, :Toit, :etagere1, :etagere2, :etagere3, :separteur1,:porte1 ,:porte2,:porte3,:porte4],
  "Armoire four 2P" => [:socle, :joue_g, :joue_d, :fond_bas,:fond_haut_f, :Toit, :etagere1, :etagere3, :separteur1, :separteur2,:porte1 ,:porte2,:porte3,:porte4],
  "Armoire four+micro 2P" => [:socle, :joue_g, :joue_d, :fond_bas,:fond_haut, :Toit, :etagere1, :separteur1, :separteur2, :separteur3,:porte1 ,:porte2,:porte3,:porte4],
  "Armoire angle_G" => [:socle, :joue_g, :joue_d, :fond, :Toit, :etagere1, :etagere2, :etagere3, :separteur1, :PF,:bande_L,:porteAGA1 ,:porteAGA2,:corn1,:corn2],
  "Armoire angle_D" => [:socle, :joue_g, :joue_d, :fond, :Toit, :etagere1, :etagere2, :etagere3, :PF,:bande_L,:porteAGA1 ,:porteAGA2,:corn1,:corn2],
  "Armoire angle_GB" => [:socle, :joue_g, :joue_d, :fond, :Toit, :etagere1, :etagere2, :etagere3, :separteur1, :PF,:bande_L,:porteAGA1 ,:porteAGA2,:corn1,:corn2],
  "Armoire angle_DB" => [:socle, :joue_g, :joue_d, :fond, :Toit, :etagere1, :etagere2, :etagere3, :PF,:bande_L,:porteAGA1 ,:porteAGA2,:corn1,:corn2],
  "colonne niche" => [:soclen, :toitn,:joue_gn, :joue_dn,:fondn,:etagere1n,:etagere2n,:etagere3n,:etagere4n],
  "joue_finition_armoire_G" => [:joue_finition_armoire_G],
  "joue_finition_armoire_P" => [:joue_finition_armoire_P],
  "fileur_ar"=> [:fileur_armoire]
}

# ======================================================
# 🔹 CLASSE PRINCIPALE : Caisson
# ======================================================
class Caisson_cuisine
  attr_reader :famille , :type, :largeur, :hauteur, :profondeur
  attr_reader :style, :accessoire, :ferrage, :couleur

  def initialize(famille:,type:, largeur:, hauteur:, profondeur:, style:, accessoire:, ferrage:, couleur: nil)
    @famille = famille
    @type = type            # "1P", "2P", "3T", "1P_sous_evier", "bas_angle"
    @largeur = largeur
    @hauteur = hauteur
    @profondeur = profondeur
    @style = style          # :moderne, :rustique
    @accessoire = accessoire # :poignee, :gola, :push
    @ferrage = ferrage      # :gauche ou :droite
    @couleur = couleur
  end

  def dims
    { l: @largeur, h: @hauteur, p: @profondeur }
  end
end

# ======================================================
# 🔹 BUILDER DE STRUCTURE MDF
# ======================================================
class StructureBuilder
  # Méthode principale qui délègue selon la famille
  def self.creer_pieces(caisson, entities)
    case caisson.famille
    when "Meuble Bas"
      creer_meuble_bas(caisson, entities)
    when "Meuble Ilot"
      creer_meuble_bas(caisson, entities)
    when "Meuble Haut"
      creer_meuble_haut(caisson, entities)
    when "Meuble Haut2"
      creer_meuble_haut2(caisson, entities)
    when "Armoire"
      creer_armoire(caisson, entities)
    else
      UI.messagebox("Famille inconnue : #{caisson.famille}")
      return {}
    end
  end

  # -------------------------
  # Meuble Bas
  # -------------------------
  def self.creer_meuble_bas(caisson, entities)
    case caisson.type
    when "1P", "2P","1P1T","2P1T","porte_bouteille","porte_pain", "2T1C","3T","2C", "joue_finition_bas","fileur_bas","Niche_B","lave_vaisselle","lave_linge","1PI", "2PI","1P1TI","2P1TI","porte_bouteilleI","porte_painI", "2T1CI","3TI","2CI", "joue_finition_basI","fileur_basI","Niche_BI","lave_vaisselleI","lave_lingeI","joue_finition_basAR_I"
      creer_bas_standard(caisson, entities)
    when "bas_angle_G","bas_angle_GI"
      creer_bas_angle(caisson, entities, :gauche)
    when "bas_angle_D","bas_angle_DI"
      creer_bas_angle(caisson, entities, :droite)
    when "bas_evier","bas_evierI"
      creer_bas_sous_evier(caisson, entities)
    when "bas_four","bas_fourI"
      creer_bas_four(caisson, entities)
    else
      UI.messagebox("Type de meuble bas inconnu : #{caisson.type}")
      return {}
    end
  end
  # -------------------------
  # Meuble Haut
  # -------------------------
  def self.creer_meuble_haut(caisson, entities)
    case caisson.type
    when "1H", "2H","1Hhotte","Haut_ref","Hotte Classique","1HAL", "2HAL","1HV","2HV","1HVG","2HVG","1PR1PR","1PR1PRV","1PRAL1PRAL","1PR1PRAL","Niche_H","joue_finition_haut","fileur_haut_ref","joue_finition_ref","fileur_haut","hotte decorative","2Hhotte","1HVG4","2HVG4","1HVG4D","2HVG4D","coin_cafe"
      creer_haut_standard(caisson, entities)
    when "haut_angle_G"
      creer_haut_angle(caisson, entities, :gauche, :simple)
    when "haut_angle_D"
      creer_haut_angle(caisson, entities, :droite, :simple)
    when "h_angle_G1PR1PR","h_angle_G1PR1PRV"
      creer_haut_angle(caisson, entities, :gauche, :relevable)
    when "h_angle_D1PR1PR","h_angle_D1PR1PRV"
      creer_haut_angle(caisson, entities, :droite, :relevable)
    else
      UI.messagebox("Type de meuble haut inconnu : #{caisson.type}")
      return {}
    end
  end

  # -------------------------
  # Meuble Haut 2
  # -------------------------
  def self.creer_meuble_haut2(caisson, entities)
    case caisson.type
    when "d1H","d1HP", "d2H","d3H","d2HP","d1HAL", "d2HAL","d3HAL","d1HV","d1HVP","d2HV","d2HVP","d1HVG","d2HVG","dNiche_H","djoue_finition_haut_2","dfileur_haut_2"
      creer_haut_standard(caisson, entities)
    when "dhaut_angle_G","dhaut_angle_GAl"
      creer_haut_angle2(caisson, entities, :gauche)
    when "d2HP_angle_G","d2HP_angle_GAL"
      creer_haut_angle(caisson, entities, :gauche, :simple)
    when "dhaut_angle_D","dhaut_angle_DAl"
      creer_haut_angle2(caisson, entities, :droite)
    when "d2HP_angle_D","d2HP_angle_DAL"
      creer_haut_angle(caisson, entities, :droite, :simple)

    else
      UI.messagebox("Type de meuble haut inconnu : #{caisson.type}")
      return {}
    end
  end
  # -------------------------
  # Armoire
  # -------------------------
  def self.creer_armoire(caisson, entities)
    l, h, p = caisson.dims.values_at(:l, :h, :p)
    case caisson.type
    when "Armoire accessoire","joue_finition_armoire_G","joue_finition_armoire_P","fileur_ar","colonne niche"
      creer_armoire_accessoire(caisson, entities)
    when "Armoire rangement", "Armoire rangement 2T","Armoire rangement 2P","Armoire rangement P","Armoire rangement 2P3T","Armoire four+micro 2P3T","Armoire four+micro 2P2T"
      creer_armoire_rangement(caisson, entities)
    when "Armoire vitree"
      cree_armoire_vitree(caisson, entities)
    when "Armoire four","Armoire four 2T","Armoire four 2P"
      creer_armoire_four(caisson, entities)
    when "Armoire four+micro","Armoire four+micro 2T","Armoire four+micro 2P"
      creer_armoire_four_micro(caisson, entities)
    when "Armoire angle_G"
      creer_armoire_angle(caisson, entities, :gauche,h)
    when "Armoire angle_GB"
      creer_armoire_angle(caisson, entities, :gauche,720.mm)
    when "Armoire angle_D"
      creer_armoire_angle(caisson, entities, :droite,h)
    when "Armoire angle_DB"
      creer_armoire_angle(caisson, entities, :droite,720.mm)

    else
      UI.messagebox("Type de armoire inconnu : #{caisson.type}")
      return {}
    end
  end

  # -------------------------
  # Sous-types Meuble Bas
  # -------------------------

  def self.creer_bas_standard(caisson, entities)
    l, h, p = caisson.dims.values_at(:l, :h, :p)
    epaisseur_joue = 18.mm
    epaisseur_fond = 5.mm
    inter_fond = 22.mm
    pieces = {}

    # ── Socle ──
    g_socle = entities.add_group
    g_socle.hidden = true
    face = g_socle.entities.add_face([0,0,0],[l,0,0],[l,p,0],[0,p,0])
    face.pushpull -epaisseur_joue
    pieces[:socle] = g_socle

    # ── Joue gauche ──
    g_jg = entities.add_group
    g_jg.hidden = true
    # Joues posées sur le socle
    face = g_jg.entities.add_face([epaisseur_joue,0,epaisseur_joue],[epaisseur_joue,p,epaisseur_joue],[epaisseur_joue,p,h],[epaisseur_joue,0,h])
    face.pushpull -epaisseur_joue
    pieces[:joue_g] = g_jg

    # ── Joue droite ──
    g_jd = entities.add_group
    g_jd.hidden = true
    face = g_jd.entities.add_face([l-epaisseur_joue,0,epaisseur_joue],[l-epaisseur_joue,p,epaisseur_joue],
                                  [l-epaisseur_joue,p,h],[l-epaisseur_joue,0,h])
    face.pushpull epaisseur_joue
    pieces[:joue_d] = g_jd

    # ── Fond ──
    g_fond = entities.add_group
    g_fond.hidden = true
    # Intercalé 17mm vers l'avant et inséré entre les joues
    face = g_fond.entities.add_face(
      [epaisseur_joue - 5.mm, p - inter_fond, epaisseur_joue - 5.mm],     # bas-gauche (décalé extérieur)
      [l - epaisseur_joue + 5.mm, p - inter_fond, epaisseur_joue - 5.mm], # bas-droite
      [l - epaisseur_joue + 5.mm, p - inter_fond, h - inter_fond + 22.mm],# haut-droite
      [epaisseur_joue - 5.mm, p - inter_fond, h - inter_fond + 22.mm]    # haut-gauche
    )
    face.pushpull -epaisseur_fond
    pieces[:fond] = g_fond

    # ── bande avant ──
    g_bande_AV = entities.add_group
    face = g_bande_AV.entities.add_face([epaisseur_joue,0,h],[l-epaisseur_joue,0,h],
                                        [l-epaisseur_joue,100.mm,h],[epaisseur_joue,100.mm,h])
    g_bande_AV.hidden = true
    face.pushpull -epaisseur_joue
    pieces[:bande_AV] = g_bande_AV

    # ── bande arriere ──
    g_bande_AR = entities.add_group
    face = g_bande_AR.entities.add_face([epaisseur_joue,p-122.mm,h],[l-epaisseur_joue,p-122.mm,h],
                                        [l-epaisseur_joue,p-22.mm,h],[epaisseur_joue,p-22.mm,h])
    g_bande_AR.hidden = true
    face.pushpull -epaisseur_joue
    pieces[:bande_AR] = g_bande_AR

    # ── étagère ──
    g_etagere = entities.add_group
    face = g_etagere.entities.add_face([epaisseur_joue,30.mm,h/2],
                                       [l-epaisseur_joue,30.mm,h/2],
                                       [l-epaisseur_joue,p-22.mm,h/2],
                                       [epaisseur_joue,p-22.mm,h/2])
    g_etagere.hidden = true
    face.pushpull -epaisseur_joue
    pieces[:etagere] = g_etagere

    pieces
  end

  # -------------------------
  # Sous-types Meuble Haut
  # -------------------------

  def self.creer_haut_standard(caisson, entities)
    l, h, p = caisson.dims.values_at(:l, :h, :p)
    epaisseur_joue = 18.mm
    epaisseur_fond = 5.mm
    inter_fond = 22.mm
    mid_z = h/2
    vide=(h-4*epaisseur_joue)/3
    pieces = {}

    # ── Socle ──
    g_socle = entities.add_group
    g_socle.hidden = true
    face = g_socle.entities.add_face(
      [epaisseur_joue,0,0],
      [l-epaisseur_joue,0,0],
      [l-epaisseur_joue,p,0],
      [epaisseur_joue,p,0])

    face.pushpull -epaisseur_joue
    pieces[:socle] = g_socle

    # ── Joue gauche ──
    g_jg = entities.add_group
    g_jg.hidden = true
    # Joues posées sur le socle
    face = g_jg.entities.add_face([epaisseur_joue,0,0],
                                  [epaisseur_joue,p,0],
                                  [epaisseur_joue,p,h],
                                  [epaisseur_joue,0,h])
    face.pushpull -epaisseur_joue
    pieces[:joue_g] = g_jg

    # ── Joue droite ──
    g_jd = entities.add_group
    g_jd.hidden = true
    face = g_jd.entities.add_face([l-epaisseur_joue,0,0],
                                  [l-epaisseur_joue,p,0],
                                  [l-epaisseur_joue,p,h],
                                  [l-epaisseur_joue,0,h])
    face.pushpull epaisseur_joue
    pieces[:joue_d] = g_jd

    # ── Fond ──
    g_fond = entities.add_group
    g_fond.hidden = true
    # Intercalé 17mm vers l'avant et inséré entre les joues
    face = g_fond.entities.add_face(
      [epaisseur_joue - 5.mm, p - inter_fond,     epaisseur_joue - 5.mm],     # bas-gauche (décalé extérieur)
      [l - epaisseur_joue + 5.mm, p - inter_fond, epaisseur_joue - 5.mm], # bas-droite
      [l - epaisseur_joue + 5.mm, p - inter_fond, h - epaisseur_joue+5.mm],# haut-droite
      [epaisseur_joue - 5.mm,     p - inter_fond, h - epaisseur_joue+5.mm]    # haut-gauche
    )
    face.pushpull -epaisseur_fond
    pieces[:fond] = g_fond

    # ── Toit ──
    g_toit = entities.add_group
    face = g_toit.entities.add_face(
      [epaisseur_joue,0,h],
      [l-epaisseur_joue,0,h],
      [l-epaisseur_joue,p,h],
      [epaisseur_joue,p,h])
    g_toit.hidden = true
    face.pushpull -epaisseur_joue
    pieces[:Toit] = g_toit

    # ── étagère ──
    g_etagere = entities.add_group
    face = g_etagere.entities.add_face([epaisseur_joue,30.mm,(h-3*epaisseur_joue)/2 + epaisseur_joue],
                                       [l-epaisseur_joue,30.mm,(h-3*epaisseur_joue)/2 + epaisseur_joue],
                                       [l-epaisseur_joue,p-inter_fond,(h-3*epaisseur_joue)/2 + epaisseur_joue],
                                       [epaisseur_joue,p-inter_fond,(h-3*epaisseur_joue)/2 + epaisseur_joue])

    g_etagere.hidden = true
    face.pushpull +epaisseur_joue
    pieces[:etagere] = g_etagere

    # ── étagère1 ──
    g_etagere1 = entities.add_group
    face = g_etagere1.entities.add_face([epaisseur_joue,30.mm,(h-4*epaisseur_joue)/3+epaisseur_joue],
                                        [l-epaisseur_joue,30.mm,(h-4*epaisseur_joue)/3+epaisseur_joue],
                                        [l-epaisseur_joue,p-inter_fond,(h-4*epaisseur_joue)/3+epaisseur_joue],
                                        [epaisseur_joue,p-inter_fond,(h-4*epaisseur_joue)/3+epaisseur_joue])

    g_etagere1.hidden = true
    face.pushpull -epaisseur_joue
    pieces[:etagere1] = g_etagere1

    # ── étagère2 ──
    g_etagere2 = entities.add_group
    face = g_etagere2.entities.add_face([epaisseur_joue,30.mm,2*((h-4*epaisseur_joue)/3+epaisseur_joue)],
                                        [l-epaisseur_joue,30.mm,2*((h-4*epaisseur_joue)/3+epaisseur_joue)],
                                        [l-epaisseur_joue,p-inter_fond,2*((h-4*epaisseur_joue)/3+epaisseur_joue)],
                                        [epaisseur_joue,p-inter_fond,2*((h-4*epaisseur_joue)/3+epaisseur_joue)])

    g_etagere2.hidden = true
    face.pushpull -epaisseur_joue
    pieces[:etagere2] = g_etagere2

    # ── separteur ──
    g_separteur = entities.add_group
    face = g_separteur.entities.add_face([epaisseur_joue  ,0,mid_z + epaisseur_joue],
                                         [l-epaisseur_joue,0,mid_z + epaisseur_joue],
                                         [l-epaisseur_joue,p-inter_fond,mid_z + epaisseur_joue/2],
                                         [epaisseur_joue  ,p-inter_fond,mid_z + epaisseur_joue/2])
    g_separteur.hidden = true
    face.pushpull -epaisseur_joue
    pieces[:separteur] = g_separteur

    # ── bande sep ──
    g = entities.add_group
    face = g.entities.add_face(
      [epaisseur_joue,0,mid_z],
      [l-epaisseur_joue,0,mid_z],
      [l-epaisseur_joue,60.mm,mid_z],
      [epaisseur_joue,60.mm,mid_z]
    )
    face.pushpull -epaisseur_joue
    g.hidden = true
    pieces[:bande_sep] = g

    # ── sepV1 ──
    g_sep1 = entities.add_group
    g_sep1.hidden = true
    face = g_sep1.entities.add_face([(l-epaisseur_joue)/3,0,epaisseur_joue],
                                    [(l-epaisseur_joue)/3,p-inter_fond,epaisseur_joue],
                                    [(l-epaisseur_joue)/3,p-inter_fond,h-epaisseur_joue],
                                    [(l-epaisseur_joue)/3,0,h-epaisseur_joue])
    face.pushpull epaisseur_joue
    pieces[:sepV1] = g_sep1

    # ── sepV2 ──
    g_sep2 = entities.add_group
    g_sep2.hidden = true
    face = g_sep2.entities.add_face([2*(l-epaisseur_joue)/3,0,epaisseur_joue],
                                    [2*(l-epaisseur_joue)/3,p-inter_fond,epaisseur_joue],
                                    [2*(l-epaisseur_joue)/3,p-inter_fond,h-epaisseur_joue],
                                    [2*(l-epaisseur_joue)/3,0,h-epaisseur_joue])
    face.pushpull epaisseur_joue
    pieces[:sepV2] = g_sep2
    pieces
  end
  # -------------------------
  # Sous-types armoire
  # -------------------------

  def self.creer_armoire_base(caisson, entities)
    l, h, p = caisson.dims.values_at(:l, :h, :p)
    epaisseur_joue = 18.mm
    epaisseur_fond = 5.mm
    inter_fond = 22.mm
    pieces = {}

    # ── Socle ──
    g_socle = entities.add_group
    g_socle.hidden = true
    face = g_socle.entities.add_face([0,0,0],[l,0,0],[l,p,0],[0,p,0])
    face.pushpull -epaisseur_joue
    pieces[:socle] = g_socle

    # ── Joue gauche ──
    g_jg = entities.add_group
    g_jg.hidden = true
    # Joues posées sur le socle
    face = g_jg.entities.add_face([epaisseur_joue,0,epaisseur_joue],
                                  [epaisseur_joue,p,epaisseur_joue],
                                  [epaisseur_joue,p,h-epaisseur_joue ],
                                  [epaisseur_joue,0,h-epaisseur_joue])
    face.pushpull -epaisseur_joue
    pieces[:joue_g] = g_jg

    # ── Joue droite ──
    g_jd = entities.add_group
    g_jd.hidden = true
    face = g_jd.entities.add_face([l-epaisseur_joue,0,epaisseur_joue],
                                  [l-epaisseur_joue,p,epaisseur_joue],
                                  [l-epaisseur_joue,p,h-epaisseur_joue ],
                                  [l-epaisseur_joue,0,h-epaisseur_joue ])
    face.pushpull epaisseur_joue
    pieces[:joue_d] = g_jd

    # ── toit ──
    g_toit = entities.add_group
    face = g_toit.entities.add_face([0 ,0,h],
                                    [l,0,h],
                                    [l,p,h],
                                    [0,p,h])
    g_toit.hidden = true
    face.pushpull -epaisseur_joue
    pieces[:Toit] = g_toit
    pieces
  end

  def self.creer_armoire_accessoire(caisson, entities)
    l, h, p = caisson.dims.values_at(:l, :h, :p)
    epaisseur_joue = 18.mm
    epaisseur_fond = 5.mm
    inter_fond = 22.mm
    pieces = creer_armoire_base(caisson, entities)

    # ── Fond ──
    g_fond = entities.add_group
    g_fond.hidden = true
    # Intercalé 17mm vers l'avant et inséré entre les joues
    face = g_fond.entities.add_face(
      [epaisseur_joue - 5.mm    , p - inter_fond, epaisseur_joue - 5.mm],     # bas-gauche (décalé extérieur)
      [l - epaisseur_joue + 5.mm, p - inter_fond, epaisseur_joue - 5.mm], # bas-droite
      [l - epaisseur_joue + 5.mm, p - inter_fond, h - epaisseur_joue+5.mm],# haut-droite
      [epaisseur_joue - 5.mm    , p - inter_fond, h - epaisseur_joue+5.mm]    # haut-gauche
    )
    face.pushpull -epaisseur_fond
    pieces[:fond] = g_fond

    pieces
  end
  def self.creer_armoire_rangement(caisson, entities)
    l, h, p = caisson.dims.values_at(:l, :h, :p)
    epaisseur_joue = 18.mm
    epaisseur_fond = 5.mm
    inter_fond = 22.mm
    pieces = creer_armoire_accessoire(caisson, entities)

    # ── separteur1 ──
    g_separteur1 = entities.add_group
    face = g_separteur1.entities.add_face([epaisseur_joue  ,0,720.mm],
                                          [l-epaisseur_joue,0,720.mm],
                                          [l-epaisseur_joue,p-inter_fond,720.mm],
                                          [epaisseur_joue  ,p-inter_fond,720.mm])
    g_separteur1.hidden = true
    face.pushpull -epaisseur_joue
    pieces[:separteur1] = g_separteur1

    # ── etagere1 ──
    g_etagere1 = entities.add_group
    face = g_etagere1.entities.add_face([epaisseur_joue  ,30.mm,369.mm],
                                        [l-epaisseur_joue,30.mm,369.mm],
                                        [l-epaisseur_joue,p-inter_fond,369.mm],
                                        [epaisseur_joue  ,p-inter_fond,369.mm])
    g_etagere1.hidden = true
    face.pushpull -epaisseur_joue
    pieces[:etagere1] = g_etagere1

    # ── etagere2 ──
    g_etagere2 = entities.add_group
    face = g_etagere2.entities.add_face([epaisseur_joue  ,30.mm,1318.mm],
                                        [l-epaisseur_joue,30.mm,1318.mm],
                                        [l-epaisseur_joue,p-inter_fond,1318.mm],
                                        [epaisseur_joue  ,p-inter_fond,1318.mm])
    g_etagere2.hidden = true
    face.pushpull -epaisseur_joue
    pieces[:etagere2] = g_etagere2

    # ── etagere3 ──
    g_etagere3 = entities.add_group
    face = g_etagere3.entities.add_face([epaisseur_joue  ,30.mm,1716.mm],
                                        [l-epaisseur_joue,30.mm,1716.mm],
                                        [l-epaisseur_joue,p-inter_fond,1716.mm],
                                        [epaisseur_joue  ,p-inter_fond,1716.mm])
    g_etagere3.hidden = true
    face.pushpull -epaisseur_joue
    pieces[:etagere3] = g_etagere3

    pieces
  end
  def self.cree_armoire_vitree(caisson, entities)
    l, h, p = caisson.dims.values_at(:l, :h, :p)
    epaisseur_joue = 18.mm
    epaisseur_fond = 5.mm
    inter_fond = 22.mm
    pieces = creer_armoire_accessoire(caisson, entities)
    vide=(h-5*epaisseur_joue)/4
    # ── etagere1 ──

    g_etagere1 = entities.add_group
    face = g_etagere1.entities.add_face([epaisseur_joue  ,30.mm,vide+epaisseur_joue],
                                        [l-epaisseur_joue,30.mm,vide+epaisseur_joue],
                                        [l-epaisseur_joue,p-inter_fond,vide+epaisseur_joue],
                                        [epaisseur_joue  ,p-inter_fond,vide+epaisseur_joue])
    g_etagere1.hidden = true
    face.pushpull -epaisseur_joue
    pieces[:etagere1] = g_etagere1
    # ── etagere2 ──

    g_etagere2 = entities.add_group
    face = g_etagere2.entities.add_face([epaisseur_joue  ,30.mm,2*(vide+epaisseur_joue)],
                                        [l-epaisseur_joue,30.mm,2*(vide+epaisseur_joue)],
                                        [l-epaisseur_joue,p-inter_fond,2*(vide+epaisseur_joue)],
                                        [epaisseur_joue  ,p-inter_fond,2*(vide+epaisseur_joue)])
    g_etagere2.hidden = true
    face.pushpull -epaisseur_joue
    pieces[:etagere2] = g_etagere2
    # ── etagere3 ──
    g_etagere3 = entities.add_group
    face = g_etagere3.entities.add_face(
      [epaisseur_joue, 30.mm, 3*(vide+epaisseur_joue)],
      [l-epaisseur_joue, 30.mm, 3*(vide+epaisseur_joue)],
      [l-epaisseur_joue, p-inter_fond, 3*(vide+epaisseur_joue)],
      [epaisseur_joue, p-inter_fond, 3*(vide+epaisseur_joue)]
    )
    g_etagere3.hidden = true
    face.pushpull epaisseur_joue
    pieces[:etagere3] = g_etagere3

    # ── etagere4 ──
    g_etagere4 = entities.add_group
    face = g_etagere4.entities.add_face(
      [epaisseur_joue, 30.mm, 4*(vide+epaisseur_joue)],
      [l-epaisseur_joue, 30.mm, 4*(vide+epaisseur_joue)],
      [l-epaisseur_joue, p-inter_fond, 4*(vide+epaisseur_joue)],
      [epaisseur_joue, p-inter_fond, 4*(vide+epaisseur_joue)]
    )
    g_etagere4.hidden = true
    face.pushpull epaisseur_joue
    pieces[:etagere4] = g_etagere4
    pieces
  end
  def self.creer_armoire_four(caisson, entities)
    l, h, p = caisson.dims.values_at(:l, :h, :p)
    epaisseur_joue = 18.mm
    epaisseur_fond = 5.mm
    inter_fond = 22.mm
    pieces = creer_armoire_base(caisson, entities)

    # ── separteur1 ──
    g_separteur1 = entities.add_group
    face = g_separteur1.entities.add_face([epaisseur_joue  ,0,720.mm],
                                          [l-epaisseur_joue,0,720.mm],
                                          [l-epaisseur_joue,p,720.mm],
                                          [epaisseur_joue  ,p,720.mm])
    g_separteur1.hidden = true
    face.pushpull -epaisseur_joue
    pieces[:separteur1] = g_separteur1

    # ── etagere1 ──
    g_etagere1 = entities.add_group
    face = g_etagere1.entities.add_face([epaisseur_joue  ,30.mm,369.mm],
                                        [l-epaisseur_joue,30.mm,369.mm],
                                        [l-epaisseur_joue,p-inter_fond,369.mm],
                                        [epaisseur_joue  ,p-inter_fond,369.mm])
    g_etagere1.hidden = true
    face.pushpull -epaisseur_joue
    pieces[:etagere1] = g_etagere1

    # ── separteur2 ──
    g_separteur2 = entities.add_group
    face = g_separteur2.entities.add_face([epaisseur_joue  ,0,1318.mm],
                                          [l-epaisseur_joue,0,1318.mm],
                                          [l-epaisseur_joue,p,1318.mm],
                                          [epaisseur_joue  ,p,1318.mm])
    g_separteur2.hidden = true
    face.pushpull -epaisseur_joue
    pieces[:separteur2] = g_separteur2

    # ── etagere3 ──
    g_etagere3 = entities.add_group
    face = g_etagere3.entities.add_face([epaisseur_joue  ,30.mm,1716.mm],
                                        [l-epaisseur_joue,30.mm,1716.mm],
                                        [l-epaisseur_joue,p-inter_fond,1716.mm],
                                        [epaisseur_joue  ,p-inter_fond,1716.mm])
    g_etagere3.hidden = true
    face.pushpull -epaisseur_joue
    pieces[:etagere3] = g_etagere3

    # ── Fond bas──
    g_fond_bas = entities.add_group
    g_fond_bas.hidden = true
    # Intercalé 17mm vers l'avant et inséré entre les joues
    face = g_fond_bas.entities.add_face(
      [epaisseur_joue - 5.mm    , p - inter_fond, epaisseur_joue - 5.mm],     # bas-gauche (décalé extérieur)
      [l - epaisseur_joue + 5.mm, p - inter_fond, epaisseur_joue - 5.mm], # bas-droite
      [l - epaisseur_joue + 5.mm, p - inter_fond, 707.mm],# haut-droite
      [epaisseur_joue - 5.mm    , p - inter_fond, 707.mm]    # haut-gauche
    )
    face.pushpull -epaisseur_fond
    pieces[:fond_bas] = g_fond_bas

    # ── Fond haut──
    g_fond_haut = entities.add_group
    g_fond_haut.hidden = true
    # Intercalé 17mm vers l'avant et inséré entre les joues
    face = g_fond_haut.entities.add_face(
      [epaisseur_joue - 5.mm    , p - inter_fond, 1313.mm],     # bas-gauche (décalé extérieur)
      [l - epaisseur_joue + 5.mm, p - inter_fond, 1313.mm], # bas-droite
      [l - epaisseur_joue + 5.mm, p - inter_fond, h - epaisseur_joue+5.mm],# haut-droite
      [epaisseur_joue - 5.mm    , p - inter_fond, h - epaisseur_joue+5.mm]    # haut-gauche
    )
    face.pushpull -epaisseur_fond
    pieces[:fond_haut] = g_fond_haut

    pieces
  end

  def self.creer_armoire_four_micro(caisson, entities)
    l, h, p = caisson.dims.values_at(:l, :h, :p)
    epaisseur_joue = 18.mm
    epaisseur_fond = 5.mm
    inter_fond = 22.mm
    pieces = creer_armoire_base(caisson, entities)

    # ── separteur1 ──
    g_separteur1 = entities.add_group
    face = g_separteur1.entities.add_face([epaisseur_joue  ,0,720.mm],
                                          [l-epaisseur_joue,0,720.mm],
                                          [l-epaisseur_joue,p,720.mm],
                                          [epaisseur_joue  ,p,720.mm])
    g_separteur1.hidden = true
    face.pushpull -epaisseur_joue
    pieces[:separteur1] = g_separteur1

    # ── etagere1 ──
    g_etagere1 = entities.add_group
    face = g_etagere1.entities.add_face([epaisseur_joue  ,30.mm,369.mm],
                                        [l-epaisseur_joue,30.mm,369.mm],
                                        [l-epaisseur_joue,p-inter_fond,369.mm],
                                        [epaisseur_joue  ,p-inter_fond,369.mm])
    g_etagere1.hidden = true
    face.pushpull -epaisseur_joue
    pieces[:etagere1] = g_etagere1

    # ── separteur2 ──
    g_separteur2 = entities.add_group
    face = g_separteur2.entities.add_face([epaisseur_joue  ,0,1318.mm],
                                          [l-epaisseur_joue,0,1318.mm],
                                          [l-epaisseur_joue,p,1318.mm],
                                          [epaisseur_joue  ,p,1318.mm])
    g_separteur2.hidden = true
    face.pushpull -epaisseur_joue
    pieces[:separteur2] = g_separteur2

    # ── separteur3 ──
    g_separteur3 = entities.add_group
    face = g_separteur3.entities.add_face([epaisseur_joue  ,0,1716.mm],
                                          [l-epaisseur_joue,0,1716.mm],
                                          [l-epaisseur_joue,p,1716.mm],
                                          [epaisseur_joue  ,p,1716.mm])
    g_separteur3.hidden = true
    face.pushpull -epaisseur_joue
    pieces[:separteur3] = g_separteur3

    # ── Fond bas──
    g_fond_bas = entities.add_group
    g_fond_bas.hidden = true
    # Intercalé 17mm vers l'avant et inséré entre les joues
    face = g_fond_bas.entities.add_face(
      [epaisseur_joue - 5.mm    , p - inter_fond, epaisseur_joue - 5.mm],     # bas-gauche (décalé extérieur)
      [l - epaisseur_joue + 5.mm, p - inter_fond, epaisseur_joue - 5.mm], # bas-droite
      [l - epaisseur_joue + 5.mm, p - inter_fond, 707.mm],# haut-droite
      [epaisseur_joue - 5.mm    , p - inter_fond, 707.mm]    # haut-gauche
    )
    face.pushpull -epaisseur_fond
    pieces[:fond_bas] = g_fond_bas

    # ── Fond haut──
    g_fond_haut = entities.add_group
    g_fond_haut.hidden = true
    # Intercalé 17mm vers l'avant et inséré entre les joues
    face = g_fond_haut.entities.add_face(
      [epaisseur_joue - 5.mm    , p - inter_fond, 1711.mm],     # bas-gauche (décalé extérieur)
      [l - epaisseur_joue + 5.mm, p - inter_fond, 1711.mm], # bas-droite
      [l - epaisseur_joue + 5.mm, p - inter_fond, h - epaisseur_joue+5.mm],# haut-droite
      [epaisseur_joue - 5.mm    , p - inter_fond, h - epaisseur_joue+5.mm]    # haut-gauche
    )
    face.pushpull -epaisseur_fond
    pieces[:fond_haut] = g_fond_haut

    pieces
  end
  def self.creer_armoire_angle(caisson, entities, ferrage,h_bande_L)
    # ferrage : :gauche ou :droite
    l, h, p = caisson.dims.values_at(:l, :h, :p)
    pieces = creer_armoire_rangement(caisson, entities)
    epaisseur_joue = 18.mm
    epaisseur_socle = 18.mm
    dacalage=150.mm
    l_PF=512.mm

    # ── PF ──
    if ferrage == :gauche

      g_PF = entities.add_group
      g_PF.hidden = true

      face = g_PF.entities.add_face(
        [epaisseur_joue, 0 , epaisseur_joue],     # bas-gauche (décalé extérieur)
        [epaisseur_joue+l_PF, 0, epaisseur_joue], # bas-droite
        [epaisseur_joue+l_PF, 0 , h-epaisseur_joue ],# haut-droite
        [epaisseur_joue , 0, h-epaisseur_joue ]
      )# haut-gauche )

      face.pushpull -epaisseur_joue
      pieces[:PF] = g_PF


      # ── bande_L ──
      g_bl = entities.add_group
      g_bl.hidden = true
      face = g_bl.entities.add_face([l_PF-100.mm,0,0],
                                    [l_PF-100.mm,-78.mm,0],
                                    [l_PF-100.mm,-78.mm,h_bande_L],
                                    [l_PF-100.mm,0,h_bande_L])
      face.pushpull -epaisseur_joue
      pieces[:bande_L] = g_bl
    else
      #PF

      g_PF = entities.add_group
      g_PF.hidden = true

      face = g_PF.entities.add_face(
        [l - epaisseur_joue-l_PF, 0 , epaisseur_joue],     # bas-gauche (décalé extérieur)
        [l - epaisseur_joue, 0, epaisseur_joue], # bas-droite
        [l - epaisseur_joue, 0 , h-epaisseur_joue ],# haut-droite
        [l - epaisseur_joue-l_PF , 0, h-epaisseur_joue ]
      )

      face.pushpull -epaisseur_joue
      pieces[:PF] = g_PF

      # ── bande_L ──
      g_bl = entities.add_group
      g_bl.hidden = true
      face = g_bl.entities.add_face([l -l_PF+100.mm,0,0],
                                    [l -l_PF+100.mm,-78.mm,0],
                                    [l -l_PF+100.mm,-78.mm,h_bande_L],
                                    [l -l_PF+100.mm,0,h_bande_L])
      face.pushpull epaisseur_joue
      pieces[:bande_L] = g_bl
    end

    pieces
  end
  def self.creer_haut_angle2(caisson, entities, ferrage)
    # ferrage : :gauche ou :droite
    l, h, p = caisson.dims.values_at(:l, :h, :p)
    pieces = creer_haut_standard(caisson, entities)
    epaisseur_joue = 18.mm
    epaisseur_socle = 18.mm
    dacalage=150.mm
    l_PF=512.mm

    # ── PF ──
    if ferrage == :gauche

      g_PF = entities.add_group
      g_PF.hidden = true

      face = g_PF.entities.add_face(
        [epaisseur_joue, 0 , epaisseur_joue],     # bas-gauche (décalé extérieur)
        [epaisseur_joue+l_PF, 0, epaisseur_joue], # bas-droite
        [epaisseur_joue+l_PF, 0 , h-epaisseur_joue ],# haut-droite
        [epaisseur_joue , 0, h-epaisseur_joue ]
      )# haut-gauche )

      face.pushpull -epaisseur_joue
      pieces[:PF] = g_PF


      # ── bande_L ──
      g_bl = entities.add_group
      g_bl.hidden = true
      face = g_bl.entities.add_face([l_PF-100.mm,0,0],
                                    [l_PF-100.mm,-78.mm,0],
                                    [l_PF-100.mm,-78.mm,h],
                                    [l_PF-100.mm,0,h])
      face.pushpull -epaisseur_joue
      pieces[:bande_L] = g_bl
    else
      #PF

      g_PF = entities.add_group
      g_PF.hidden = true

      face = g_PF.entities.add_face(
        [l - epaisseur_joue-l_PF, 0 , epaisseur_joue],     # bas-gauche (décalé extérieur)
        [l - epaisseur_joue, 0, epaisseur_joue], # bas-droite
        [l - epaisseur_joue, 0 , h-epaisseur_joue ],# haut-droite
        [l - epaisseur_joue-l_PF , 0, h-epaisseur_joue ]
      )

      face.pushpull -epaisseur_joue
      pieces[:PF] = g_PF

      # ── bande_L ──
      g_bl = entities.add_group
      g_bl.hidden = true
      face = g_bl.entities.add_face([l -l_PF+100.mm,0,0],
                                    [l -l_PF+100.mm,-78.mm,0],
                                    [l -l_PF+100.mm,-78.mm,h],
                                    [l -l_PF+100.mm,0,h])
      face.pushpull epaisseur_joue
      pieces[:bande_L] = g_bl
    end

    pieces
  end
  def self.creer_bas_angle(caisson, entities, ferrage)
    # ferrage : :gauche ou :droite
    l, h, p = caisson.dims.values_at(:l, :h, :p)
    pieces = creer_bas_standard(caisson, entities)
    epaisseur_joue = 18.mm
    epaisseur_socle = 18.mm
    dacalage=150.mm
    l_PF=512.mm

    # ── PF ──
    if ferrage == :gauche

      g_PF = entities.add_group
      g_PF.hidden = true

      face = g_PF.entities.add_face(
        [epaisseur_joue, 0 , epaisseur_joue],     # bas-gauche (décalé extérieur)
        [epaisseur_joue+l_PF, 0, epaisseur_joue], # bas-droite
        [epaisseur_joue+l_PF, 0 , h-epaisseur_joue ],# haut-droite
        [epaisseur_joue , 0, h-epaisseur_joue ]
      )# haut-gauche )

      face.pushpull -epaisseur_joue
      pieces[:PF] = g_PF


      # ── bande_L ──
      g_bl = entities.add_group
      g_bl.hidden = true
      face = g_bl.entities.add_face([l_PF-100.mm,0,0],
                                    [l_PF-100.mm,-78.mm,0],
                                    [l_PF-100.mm,-78.mm,h],
                                    [l_PF-100.mm,0,h])
      face.pushpull -epaisseur_joue
      pieces[:bande_L] = g_bl

      #── extension gauche ──
      g_ext = entities.add_group
      g_ext.hidden = true
      face = g_ext.entities.add_face(
        [-150.mm, 0 , 0],     # bas-gauche (décalé extérieur)
        [epaisseur_joue+l_PF, 0, 0], # bas-droite
        [epaisseur_joue+l_PF, 0 , 1.mm ],# haut-droite
        [-150.mm , 0, 1.mm ]
      )# haut-gauche )

      face.pushpull 0
      pieces[:ext] = g_ext

    else
      #PF

      g_PF = entities.add_group
      g_PF.hidden = true

      face = g_PF.entities.add_face(
        [l - epaisseur_joue-l_PF, 0 , epaisseur_joue],     # bas-gauche (décalé extérieur)
        [l - epaisseur_joue, 0, epaisseur_joue], # bas-droite
        [l - epaisseur_joue, 0 , h-epaisseur_joue ],# haut-droite
        [l - epaisseur_joue-l_PF , 0, h-epaisseur_joue ]
      )

      face.pushpull -epaisseur_joue
      pieces[:PF] = g_PF

      # ── bande_L ──
      g_bl = entities.add_group
      g_bl.hidden = true
      face = g_bl.entities.add_face([l -l_PF+100.mm,0,0],
                                    [l -l_PF+100.mm,-78.mm,0],
                                    [l -l_PF+100.mm,-78.mm,h],
                                    [l -l_PF+100.mm,0,h])
      face.pushpull epaisseur_joue
      pieces[:bande_L] = g_bl
      #── extension droite ──
      g_ext = entities.add_group
      g_ext.hidden = true
      face = g_ext.entities.add_face(
        [l - epaisseur_joue-l_PF, 0 , 0],     # bas-gauche (décalé extérieur)
        [l +150.mm, 0, 0], # bas-droite
        [l +150.mm, 0 , 1.mm ],# haut-droite
        [l - epaisseur_joue-l_PF , 0, 1.mm ]
      )

      face.pushpull 0
      pieces[:ext] = g_ext
    end

    pieces
  end

  def self.creer_bas_sous_evier(caisson, entities)
    pieces = creer_bas_standard(caisson, entities)

    l, h, p = caisson.dims.values_at(:l, :h, :p)

    epaisseur_joue = 18.mm
    epaisseur_socle = 18.mm
    profondeur_socle = 500.mm
    inter_fond = 22.mm

    # ─────────────────────
    # 1️⃣ SOCLE profondeur 500
    # ─────────────────────
    socle = pieces[:socle]
    if socle.is_a?(Sketchup::Group)
      socle.entities.clear!

      face = socle.entities.add_face(
        [0, 0, 0],
        [l, 0, 0],
        [l, profondeur_socle, 0],
        [0, profondeur_socle, 0]
      )

      face.pushpull -epaisseur_socle
    end

    # ─────────────────────
    # 2️⃣ BANDE_B (bande basse arrière)
    # ─────────────────────
    g_bande_B = entities.add_group
    g_bande_B.hidden = true

    face = g_bande_B.entities.add_face(
      [epaisseur_joue, profondeur_socle-epaisseur_joue, epaisseur_joue],              # bas-gauche
      [l - epaisseur_joue, profondeur_socle-epaisseur_joue, epaisseur_joue],          # bas-droite
      [l - epaisseur_joue, profondeur_socle-epaisseur_joue, epaisseur_joue + 100.mm], # haut-droite
      [epaisseur_joue, profondeur_socle-epaisseur_joue, epaisseur_joue + 100.mm]      # haut-gauche
    )

    face.pushpull -epaisseur_joue
    pieces[:bande_B] = g_bande_B

    pieces
  end



  def self.creer_bas_four(caisson, entities)
    pieces = creer_bas_standard(caisson, entities)
    l, h, p = caisson.dims.values_at(:l, :h, :p)
    epaisseur_etagere=18.mm
    etagere = pieces[:etagere]
    if etagere.is_a?(Sketchup::Group)
      etagere.entities.clear!

      face = etagere.entities.add_face(
        [epaisseur_etagere, 0, 120.mm],
        [l-epaisseur_etagere, 0, 120.mm],
        [l-epaisseur_etagere, p-22.mm, 120.mm],
        [epaisseur_etagere, p-22.mm, 120.mm]
      )

      face.pushpull -epaisseur_etagere
    end

    pieces
  end

  def self.creer_haut_angle(caisson, entities, ferrage, type_angle = :simple)
    # ferrage : :gauche / :droite
    # type_angle : :simple / :compose

    l, h, p = caisson.dims.values_at(:l, :h, :p)
    pieces = creer_haut_standard(caisson, entities)

    ep = 18.mm
    l_PF = 352.mm
    mid_z = h / 2

    # ======================================================
    # 🔹 MÉTHODE UTILITAIRE POUR CRÉER UNE PF
    # ======================================================
    creer_pf = lambda do |x_start, z1, z2|
      g = entities.add_group
      face = g.entities.add_face(
        [x_start, 0, z1],
        [x_start + l_PF, 0, z1],
        [x_start + l_PF, 0, z2],
        [x_start, 0, z2]
      )
      face.pushpull -ep
      g.hidden = true
      g
    end

    # ======================================================
    # 🔹 POSITION X SELON FERRAGE
    # ======================================================
    if ferrage == :gauche
      x_pf = ep
      x_bl = l_PF - 100.mm
      sens_bl = -ep
    else
      x_pf = l - ep - l_PF
      x_bl = l - l_PF + 100.mm
      sens_bl = ep
    end

    # ======================================================
    # 🔹 PF SIMPLE (1 PLAQUE)
    # ======================================================
    if type_angle == :simple
      pieces[:PF] = creer_pf.call(x_pf, ep, h - ep)
      pieces[:PFp] = creer_pf.call(x_pf, ep, h - ep)
      # ======================================================
      # 🔹 PF COMPOSÉ (2 PLAQUES)
      # ======================================================
    else
      pieces[:PF1] = creer_pf.call(x_pf, ep, mid_z - ep)
      pieces[:PF2] = creer_pf.call(x_pf, mid_z + ep, h - ep)
    end

    # ======================================================
    # 🔹 BANDE L (INCHANGÉE)
    # ======================================================
    g_bl = entities.add_group
    g_bl.hidden = true

    face = g_bl.entities.add_face(
      [x_bl, 0, 0],
      [x_bl, -78.mm, 0],
      [x_bl, -78.mm, h],
      [x_bl, 0, h]
    )
    face.pushpull sens_bl

    pieces[:bande_L] = g_bl

    pieces
  end
  def self.matiere_transparente
    model = Sketchup.active_model
    mats  = model.materials

    mat = mats["EXTENSION_DEBUG"]
    return mat if mat

    mat = mats.add("EXTENSION_DEBUG")
    mat.color = Sketchup::Color.new(255, 0, 0)
    mat.alpha = 0.15   # 0 = invisible / 1 = opaque
    mat
  end

  def self.importer_four(caisson, entities)
    model = Sketchup.active_model

    chemin = "C:/Users/pc/Documents/SketchUp/electromenager/four.skp"
    return UI.messagebox("Four introuvable") unless File.exist?(chemin)

    definition = model.definitions.load(chemin)
    instance = entities.add_instance(definition, IDENTITY)

    # Dimensions caisson
    l = caisson.dims[:l]
    h = caisson.dims[:h]
    p = caisson.dims[:p]

    # Dimensions standard four
    largeur_four = 595.mm
    hauteur_four = 595.mm

    # ───────────────
    # POSITION LOGIQUE
    # ───────────────
    x = (l - largeur_four) / 2        # centré
    y = 0.mm                          # façade
    z = 900.mm                        # hauteur standard four

    tr = Geom::Transformation.translation([x, y, z])
    instance.transform!(tr)

    instance.name = "Four encastré"
    instance
  end
  def self.creer_bande(entities, x_pos, h, color, nom)
    g = entities.add_group
    g.set_attribute("CAISSON", "role", "lumiere")
    g.hidden = false
    face = g.entities.add_face([x_pos,60.mm,18.mm],
                               [x_pos,80.mm,18.mm],
                               [x_pos,80.mm,h-18.mm],
                               [x_pos,60.mm,h-18.mm])
    face.pushpull(5.mm)
    g.entities.grep(Sketchup::Face).each do |f|
      f.material = color
      f.back_material = color
    end
    g.hidden = true
    g
  end

end
# ======================================================
# 🔹 BUILDER D’ASSEMBLAGE OPTIMISÉ (version simplifiée)
# ======================================================
class AssemblageBuilder
  def self.assembler(caisson, pieces, entities)
    return nil unless pieces.is_a?(Hash) && !pieces.empty?

    g_caisson = entities.add_group

    # 🔹 Déterminer les pièces à insérer à partir de PIECES_PAR_TYPE
    pieces_a_inserer = PIECES_PAR_TYPE[caisson.type] || []

    # Ajouter chaque pièce en tant qu'instance unique
    pieces_a_inserer.each do |p|
      next unless pieces[p]
      g_caisson.entities.add_instance(pieces[p].definition, Geom::Transformation.new)
    end

    g_caisson
  end

  # 🔹 Méthode pour copier un groupe dans un autre (inchangé)
  def self.copy_group_into(parent_group, group_to_copy)
    new_group = parent_group.entities.add_group
    group_to_copy.entities.each do |e|
      case e
      when Sketchup::Face
        new_group.entities.add_face(e.vertices.map(&:position))
      when Sketchup::Edge
        new_group.entities.add_edges(e.start.position, e.end.position)
      when Sketchup::Group
        copy_group_into(new_group, e) # récursif
      end
    end
  end
end


# ======================================================
# 🔹 BUILDER DE FAÇADES
# ======================================================
class FacadeBuilder

  EPAISSEUR_FACADE = 18.mm
  JEU = 2.mm

  # ======================================================
  # POINT D’ENTRÉE
  # ======================================================
  def self.dessiner(caisson, g)
    @hauteur = caisson.dims[:h]

    has_gola      = caisson.accessoire == :gola
    is_meuble_bas = ["meuble bas", "meuble ilot"].include?(caisson.famille.to_s.downcase)
    is_excluded   = ["joue_finition_bas", "fileur_bas", "joue_finition_basi", "joue_finition_basar_i"].include?(caisson.type.to_s.downcase)
    if has_gola && is_meuble_bas && !is_excluded
      puts "✅ CONDITION OK → -40 mm appliqué"
      @hauteur -= 40.mm
    else

    end

    case caisson.type
      #---------- dessiner joue de finition------
    when "joue_finition_bas"
      dessiner_joue_finition(caisson, g, 16.mm,20.mm,0)
    when "joue_finition_basI"
      dessiner_joue_finition(caisson, g, 0,20.mm,0)
    when "joue_finition_basAR_I"
      dessiner_joue_finition_AR(caisson, g,0)
    when "joue_finition_haut","joue_finition_armoire_G","joue_finition_armoire_P","djoue_finition_haut_2","joue_finition_ref"
      dessiner_joue_finition(caisson, g, 0,20.mm,0)
      # ---------------- PORTES ----------------
    when "1P","porte_bouteille","porte_pain","1PI","porte_bouteilleI","porte_painI","1H","d1H","d1HP"
      dessiner_porte(caisson, g, 0, caisson.dims[:l],0,@hauteur)
    when"fileur_bas","fileur_basI","fileur_haut","fileur_haut_ref","dfileur_haut_2","fileur_ar"
      porte_plane(caisson, g, -2.mm, caisson.dims[:l]+4.mm,0,@hauteur)
    when "2P","bas_evier","2PI","bas_evierI","2H","d2H","2Hhotte","d2HP"
      l2 = caisson.dims[:l] / 2
      dessiner_porte(caisson, g, 0, l2,0,@hauteur)
      dessiner_porte(caisson, g, l2, l2,0,@hauteur)
    when"1P1T","1P1TI"
      dessiner_porte(caisson, g, 0, caisson.dims[:l],0,@hauteur-153.mm)
      dessiner_tiroir(caisson, g, @hauteur-150.mm, 150.mm)
    when"2P1T","2P1TI"
      l2 = caisson.dims[:l] / 2
      dessiner_porte(caisson, g, 0, l2,0,@hauteur-153.mm)
      dessiner_porte(caisson, g, l2, l2,0,@hauteur-153.mm)
      dessiner_tiroir(caisson, g, @hauteur-150.mm, 150.mm)
    when "1HV","d1HV","d1HVP"
      dessiner_porte_vitree(caisson, g, 0, caisson.dims[:l]-2.mm,0,@hauteur)
      dessiner_lumiere(caisson, g,@hauteur,0,caisson.dims[:l] )
    when "2HV","d2HV","d2HVP"
      l2 = caisson.dims[:l] / 2
      dessiner_porte_vitree(caisson, g, 0, l2-2.mm,0,@hauteur)
      dessiner_porte_vitree(caisson, g, l2+2.mm, l2,0,@hauteur)
      dessiner_lumiere(caisson, g,@hauteur,0,caisson.dims[:l] )
    when "d3H"
      largeur_porte=(caisson.dims[:l]-12.mm)/3
      dessiner_porte(caisson, g, 0,largeur_porte+4.mm,0,@hauteur)
      dessiner_porte(caisson, g, largeur_porte+4.mm,largeur_porte+4.mm,0,@hauteur)
      dessiner_porte(caisson, g, 2*largeur_porte+8.mm, largeur_porte+4.mm,0,@hauteur)
    when "1HAL","d1HAL"
      dessiner_porte_aluminium(caisson, g, 0, caisson.dims[:l]-2.mm,0,@hauteur)
      dessiner_lumiere(caisson, g,@hauteur,0,caisson.dims[:l])
    when "2HAL","d2HAL"
      l2 = caisson.dims[:l] / 2
      dessiner_porte_aluminium(caisson, g, 0, l2-2.mm,0,@hauteur)
      dessiner_porte_aluminium(caisson, g, l2+2.mm, l2, 0,@hauteur)
      dessiner_lumiere(caisson, g,@hauteur,0,caisson.dims[:l])
    when "d3HAL"
      l=caisson.dims[:l]
      largeur_porte=(l-12.mm)/3
      dessiner_porte_aluminium(caisson, g, 2.mm,largeur_porte,0,@hauteur)
      dessiner_porte_aluminium(caisson, g, largeur_porte+6.mm,largeur_porte,0,@hauteur)
      dessiner_porte_aluminium(caisson, g, 2*largeur_porte+10.mm, largeur_porte,0,@hauteur)
      dessiner_lumiere(caisson, g,@hauteur,0,l)
    when "Hotte Classique"
      l2 = caisson.dims[:l] / 2
      ep=18.mm
      dessiner_porte(caisson, g, 0, l2,50.mm,@hauteur)
      dessiner_porte(caisson, g, l2, l2,50.mm,@hauteur)
      dessiner_joue_finition(caisson, g, 0,0,0)
      dessiner_joue_finition(caisson, g, 0,0,caisson.dims[:l]-ep)
      dessiner_cadre_h(caisson, g, 0,caisson.dims[:l],caisson.dims[:p],50.mm)

    when"1HVG"
      l = caisson.dims[:l]
      dessiner_porte_grille(caisson, g, 0,l,0,@hauteur)
      dessiner_lumiere(caisson, g,@hauteur,0,l)
    when"1HVG4"
      l = caisson.dims[:l]
      dessiner_porte_grille8(caisson, g, 0,l,0,@hauteur)
      dessiner_lumiere(caisson, g,@hauteur,0,l)
    when"1HVG4D"
      l = caisson.dims[:l]
      dessiner_porte_grille8_double(caisson, g, 0,l,0,@hauteur)
      dessiner_lumiere(caisson, g,@hauteur,0,l)
    when"2HVG"
      l2 = caisson.dims[:l] / 2
      dessiner_porte_grille(caisson, g, 0, l2-2.mm,0,@hauteur)
      dessiner_porte_grille(caisson, g, l2+2.mm, l2, 0,@hauteur)
      dessiner_lumiere(caisson, g,@hauteur,0,2*l2)
    when"2HVG4"
      l2 = caisson.dims[:l] / 2
      dessiner_porte_grille8(caisson, g, 0, l2-2.mm,0,@hauteur)
      dessiner_porte_grille8(caisson, g, l2+2.mm, l2, 0,@hauteur)
      dessiner_lumiere(caisson, g,@hauteur,0,2*l2)
    when"2HVG4D"
      l2 = caisson.dims[:l] / 2
      dessiner_porte_grille8_double(caisson, g, 0, l2-2.mm,0,@hauteur)
      dessiner_porte_grille8_double(caisson, g, l2+2.mm, l2, 0,@hauteur)
      dessiner_lumiere(caisson, g,@hauteur,0,2*l2)
    when "1PR1PR"
      dessiner_porte(caisson, g, 0, caisson.dims[:l],0,@hauteur/2-2.mm)
      dessiner_porte(caisson, g, 0, caisson.dims[:l],@hauteur/2+2.mm,@hauteur)
    when "1PR1PRV"
      dessiner_porte_vitree(caisson, g, 0, caisson.dims[:l],0,@hauteur/2-2.mm)
      dessiner_porte(caisson, g, 0, caisson.dims[:l],@hauteur/2+2.mm,@hauteur)
      dessiner_lumiere(caisson, g,@hauteur,0,caisson.dims[:l])
    when "1PR1PRAL"
      dessiner_porte_aluminium(caisson, g, 0, caisson.dims[:l],0,@hauteur/2-2.mm)
      dessiner_porte(caisson, g, 0, caisson.dims[:l],@hauteur/2+2.mm,@hauteur)
      dessiner_lumiere(caisson, g,@hauteur,0,caisson.dims[:l])
    when "1PRAL1PRAL"
      dessiner_porte_aluminium(caisson, g, 0, caisson.dims[:l],0,@hauteur/2-2.mm)
      dessiner_porte_aluminium(caisson, g, 0, caisson.dims[:l],@hauteur/2+2.mm,@hauteur)
      dessiner_lumiere(caisson, g,@hauteur,0,caisson.dims[:l])
    when "haut_angle_G","d2HP_angle_G"
      l = caisson.dims[:l]
      decalage = 348.mm
      l0 = l - decalage
      dessiner_porte(caisson, g, l - l0, l0, 0, @hauteur)
      position_bande = l - l0 - 78.mm
      creer_corriere( g, position_x: position_bande, hauteur: @hauteur, sens: :gauche  )
    when "d2HP_angle_GAL"
      l = caisson.dims[:l]
      decalage = 348.mm
      l0 = l - decalage
      dessiner_porte_aluminium(caisson, g, l - l0, l0, 0, @hauteur)
      position_bande = l - l0 - 78.mm
      creer_corriere( g, position_x: position_bande, hauteur: @hauteur, sens: :gauche  )

    when "haut_angle_D","d2HP_angle_D"
      l = caisson.dims[:l]
      decalage = 348.mm
      l0 = l - decalage
      dessiner_porte(caisson, g, 0, l0,0,@hauteur)
      creer_corriere(  g,  position_x: l0,  hauteur: @hauteur,  sens: :droite  )
    when "d2HP_angle_DAL"
      l = caisson.dims[:l]
      decalage = 348.mm
      l0 = l - decalage
      dessiner_porte_aluminium(caisson, g, 0, l0,0,@hauteur)
      creer_corriere(  g,  position_x: l0,  hauteur: @hauteur,  sens: :droite  )
    when "h_angle_D1PR1PR"
      l = caisson.dims[:l]
      decalage = 348.mm
      l0 = l - decalage
      dessiner_porte(caisson, g, 0,l0,0,@hauteur/2-2.mm)
      dessiner_porte(caisson, g, 0,l0,@hauteur/2+2.mm,@hauteur)
      creer_corriere(  g,  position_x: l0,  hauteur: @hauteur,  sens: :droite  )
    when "h_angle_G1PR1PR"
      l = caisson.dims[:l]
      decalage = 348.mm
      l0 = l - decalage
      dessiner_porte(caisson, g, l - l0, l0, 0,@hauteur/2-2.mm)
      dessiner_porte(caisson, g, l - l0, l0,@hauteur/2+2.mm,@hauteur)
      position_bande = l - l0 - 78.mm
      creer_corriere( g, position_x: position_bande, hauteur: @hauteur, sens: :gauche  )
    when "h_angle_D1PR1PRV"
      l = caisson.dims[:l]
      decalage = 348.mm
      l0 = l - decalage
      dessiner_porte_vitree(caisson, g, 0, l0,0,@hauteur/2-2.mm)
      dessiner_porte(caisson, g, 0,l0,@hauteur/2+2.mm,@hauteur)
      creer_corriere(  g,  position_x: l0,  hauteur: @hauteur,  sens: :droite  )
    when "h_angle_G1PR1PRV"
      l = caisson.dims[:l]
      decalage = 348.mm
      l0 = l - decalage
      dessiner_porte_vitree(caisson, g, l - l0, l0, 0,@hauteur/2-2.mm)
      dessiner_porte(caisson, g, l - l0, l0,@hauteur/2+2.mm,@hauteur)
      position_bande = l - l0 - 78.mm
      creer_corriere( g, position_x: position_bande, hauteur: @hauteur, sens: :gauche  )
    when "bas_four","bas_fourI"
      dessiner_bas_four(caisson, g) # <-- ici, notre tiroir unique

    when "bas_angle_G","bas_angle_GI","dhaut_angle_G"
      l = caisson.dims[:l]
      decalage = 508.mm
      l0 = l - decalage
      dessiner_porte(caisson, g, l - l0, l0, 0, @hauteur)
      position_bande = l - l0 - 78.mm
      creer_corriere( g, position_x: position_bande, hauteur: @hauteur, sens: :gauche  )
    when "dhaut_angle_GAl"
      l = caisson.dims[:l]
      decalage = 508.mm
      l0 = l - decalage
      dessiner_porte_aluminium(caisson, g, l - l0, l0, 0, @hauteur)
      position_bande = l - l0 - 78.mm
      creer_corriere( g, position_x: position_bande, hauteur: @hauteur, sens: :gauche  )
    when "bas_angle_D","bas_angle_DI","dhaut_angle_D"
      decalage = 508.mm
      l0 = caisson.dims[:l] - decalage
      dessiner_porte(caisson, g, 0, l0, 0, @hauteur)
      creer_corriere(  g,  position_x: l0,  hauteur: @hauteur,  sens: :droite  )
    when "dhaut_angle_DAl"
      decalage = 508.mm
      l0 = caisson.dims[:l] - decalage
      dessiner_porte_aluminium(caisson, g, 0, l0, 0, @hauteur)
      creer_corriere(  g,  position_x: l0,  hauteur: @hauteur,  sens: :droite  )
    when "1Hhotte"
      dessiner_porte(caisson, g, 0, caisson.dims[:l],0,@hauteur)
      # dessiner_hotte(caisson, g, 0, caisson.dims[:l],1570.mm)
    when "Haut_ref"
      dessiner_porte(caisson, g, 0, caisson.dims[:l],0,@hauteur)
      #dessiner_ref(caisson, g, 0, caisson.dims[:l],0.mm)
      #*********************façades des armoires**************************
    when "coin_cafe"
      dessiner_coin_cafe(caisson, g, caisson.dims[:l],caisson.dims[:p],@hauteur)
    when "Armoire accessoire"
      dessiner_porte(caisson, g, 0, caisson.dims[:l],0,@hauteur)
    when "Armoire rangement"
      h_gola = (caisson.accessoire == :gola ? 680.mm : 720.mm)
      dessiner_porte(caisson, g, 0, caisson.dims[:l],0,h_gola)
      dessiner_porte(caisson, g, 0, caisson.dims[:l],723.mm,@hauteur)
    when "Armoire rangement P"
      l = caisson.dims[:l]
      dessiner_porte(caisson, g, 0, l-2.mm,0,@hauteur)
    when "Armoire rangement 2P3T"
      l2 = caisson.dims[:l] / 2
      h_gola = (caisson.accessoire == :gola ? 680.mm : 720.mm)
      dessiner_porte(caisson, g, 0, l2-2.mm,723.mm,@hauteur)
      dessiner_porte(caisson, g, l2+2.mm, l2,723.mm,@hauteur)
      dessiner_tiroirs(caisson, g, h_gola, 3)
    when "Armoire four+micro 2P3T"
      l2 = caisson.dims[:l] / 2
      h_gola = (caisson.accessoire == :gola ? 680.mm : 720.mm)
      dessiner_porte(caisson, g, 0, l2-2.mm,1710.mm,@hauteur)
      dessiner_porte(caisson, g, l2+2.mm, l2,1710.mm,@hauteur)
      dessiner_tiroirs(caisson, g, h_gola, 3)
    when "Armoire four+micro 2P2T"
      l2 = caisson.dims[:l] / 2
      h_gola = (caisson.accessoire == :gola ? 680.mm : 720.mm)
      dessiner_porte(caisson, g, 0, l2-2.mm,1710.mm,@hauteur)
      dessiner_porte(caisson, g, l2+2.mm, l2,1710.mm,@hauteur)
      dessiner_tiroirs(caisson, g, h_gola, 2)
    when "Armoire four"
      h_gola = (caisson.accessoire == :gola ? 680.mm : 720.mm)
      dessiner_porte(caisson, g, 0, caisson.dims[:l],0,h_gola)
      dessiner_porte(caisson, g, 0, caisson.dims[:l],1312.mm,@hauteur)
      #dessiner_four(caisson, g, 0, caisson.dims[:l],720.mm)
    when "Armoire four+micro"
      h_gola = (caisson.accessoire == :gola ? 680.mm : 720.mm)
      dessiner_porte(caisson, g, 0, caisson.dims[:l],0,h_gola)
      dessiner_porte(caisson, g, 0, caisson.dims[:l],1710.mm,@hauteur)
    when "Armoire rangement 2T"
      h_gola = (caisson.accessoire == :gola ? 680.mm : 720.mm)
      dessiner_tiroirs(caisson, g, h_gola, 2)
      dessiner_porte(caisson, g, 0, caisson.dims[:l],723.mm,@hauteur)
    when "Armoire four 2T"
      h_gola = (caisson.accessoire == :gola ? 680.mm : 720.mm)
      dessiner_tiroirs(caisson, g, h_gola, 2)
      dessiner_porte(caisson, g, 0, caisson.dims[:l],1312.mm,@hauteur)
    when "Armoire four+micro 2T"
      h_gola = (caisson.accessoire == :gola ? 680.mm : 720.mm)
      dessiner_tiroirs(caisson, g, h_gola, 2)
      dessiner_porte(caisson, g, 0, caisson.dims[:l],1710.mm,@hauteur)
      # dessiner_four_MO(caisson, g, 0, caisson.dims[:l],720.mm)
    when "Armoire rangement 2P"
      l2 = caisson.dims[:l] / 2
      h_gola = (caisson.accessoire == :gola ? 680.mm : 720.mm)
      dessiner_porte(caisson, g, 0, l2-2.mm,0,h_gola)
      dessiner_porte(caisson, g, l2+2.mm, l2,0,h_gola)
      dessiner_porte(caisson, g, 0, l2-2.mm,723.mm,@hauteur)
      dessiner_porte(caisson, g, l2+2.mm, l2,723.mm,@hauteur)
    when "Armoire four 2P"
      l2 = caisson.dims[:l] / 2
      h_gola = (caisson.accessoire == :gola ? 680.mm : 720.mm)
      dessiner_porte(caisson, g, 0, l2-2.mm,0,h_gola)
      dessiner_porte(caisson, g, l2+2.mm, l2,0,h_gola)
      dessiner_porte(caisson, g, 0, l2-2.mm,1312.mm,@hauteur)
      dessiner_porte(caisson, g, l2+2.mm, l2,1312.mm,@hauteur)
      dessiner_four(caisson, g, 0, caisson.dims[:l],720.mm)
    when "Armoire four+micro 2P"
      l2 = caisson.dims[:l] / 2
      h_gola = (caisson.accessoire == :gola ? 680.mm : 720.mm)
      dessiner_porte(caisson, g, 0, l2-2.mm,0,h_gola)
      dessiner_porte(caisson, g, l2+2.mm, l2,0,h_gola)
      dessiner_porte(caisson, g, 0, l2-2.mm,1710.mm,@hauteur)
      dessiner_porte(caisson, g, l2+2.mm, l2,1710.mm,@hauteur)
      #dessiner_four_MO(caisson, g, 0, caisson.dims[:l],720.mm)
    when "Armoire angle_G"
      l = caisson.dims[:l]
      decalage = 508.mm
      l0 = l - decalage
      h_gola = (caisson.accessoire == :gola ? 680.mm : 720.mm)
      dessiner_porte(caisson, g, l - l0, l0, 0,h_gola)
      dessiner_porte(caisson, g, l - l0, l0, 723.mm,@hauteur)
      position_bande = l - l0 - 78.mm
      creer_corriere( g, position_x: position_bande, hauteur: @hauteur, sens: :gauche  )

    when "Armoire angle_GB"
      l = caisson.dims[:l]
      decalage = 508.mm
      l0 = l - decalage
      h_gola = (caisson.accessoire == :gola ? 680.mm : 720.mm)
      dessiner_porte(caisson, g, l - l0, l0, 0,h_gola)
      dessiner_porte(caisson, g, l - l0, l0, 723.mm,@hauteur)
      position_bande = l - l0 - 78.mm
      creer_corriere( g, position_x: position_bande, hauteur: 720.mm, sens: :gauche  )

    when "Armoire angle_D"
      decalage = 508.mm
      l0 = caisson.dims[:l] - decalage
      h_gola = (caisson.accessoire == :gola ? 680.mm : 720.mm)
      dessiner_porte(caisson, g, 0, l0, 0,h_gola)
      dessiner_porte(caisson, g, 0, l0,723.mm,@hauteur)
      creer_corriere(  g,  position_x: l0,  hauteur: @hauteur,  sens: :droite  )
    when "Armoire angle_DB"
      decalage = 508.mm
      l0 = caisson.dims[:l] - decalage
      h_gola = (caisson.accessoire == :gola ? 680.mm : 720.mm)
      dessiner_porte(caisson, g, 0, l0, 0,h_gola)
      dessiner_porte(caisson, g, 0, l0,723.mm,@hauteur)
      creer_corriere(  g,  position_x: l0,  hauteur: 720.mm,  sens: :droite  )
    when"Armoire vitree"
      dessiner_porte_aluminium(caisson, g, 0, caisson.dims[:l],0,@hauteur)
      dessiner_lumiere(caisson, g,@hauteur,0,caisson.dims[:l])
      # ---------------- TIROIRS ----------------
      #
    when "3T","3TI"
      dessiner_tiroirs(caisson, g, @hauteur, 3)
    when "2C","2CI"
      dessiner_tiroirs(caisson, g, @hauteur, 2)
    when "2T1C","2T1CI"
      dessiner_1T2C(caisson, g, @hauteur) # 1 bas + 2 tiroirs haut
    when "Niche_B","Niche_BI","Niche_H","colonne niche","dNiche_H"
      dessiner_Niche(caisson, g)

    end
  end

  # ======================================================
  # LOGIQUE TIROIRS (GLOBAL)
  # ======================================================
  def self.dessiner_tiroirs(caisson, g, hauteur, nb, decalage_gola_val = 40.mm)
    decalage_gola = (caisson.accessoire == :gola ? decalage_gola_val : 0.mm)
    jeu = 3.mm   # 🔹 jeu entre tiroirs si nb >= 3

    if decalage_gola > 0 && nb > 1
      # 🔹 hauteur de chaque tiroir (uniforme)
      h_tiroir = (hauteur - decalage_gola) / nb.to_f

      nb.times do |i|
        y = i * h_tiroir

        # ajouter l'espace decalage_gola après le premier tiroir
        y += decalage_gola if i > 0

        # 🔹 ajouter jeu entre 2e et 3e tiroir seulement
        y += jeu if nb >= 3 && i == 2

        dessiner_tiroir(caisson, g, y, h_tiroir)
      end

    else
      # 🔹 tiroirs uniformes classiques avec jeu
      jeu = 3.mm
      h_tiroir = (hauteur - (nb - 1) * jeu) / nb.to_f  # 🔹 réduire hauteur pour jeu total

      nb.times do |i|
        y = i * (h_tiroir + jeu)   # 🔹 chaque tiroir décalé pour le jeu
        dessiner_tiroir(caisson, g, y, h_tiroir)
      end
    end
  end




  def self.dessiner_1T2C(caisson, g,hauteur)
    total = hauteur
    if caisson.accessoire == :gola
      # ---------------- Avec Gola ----------------
      decalage_gola = 40.mm
      h_bas = 320.mm          # premier tiroir bas
      y_haut = h_bas + decalage_gola

      reste = hauteur - y_haut   # hauteur restante pour les 2 tiroirs supérieurs + jeu
      jeu = 3.mm
      h_haut = (reste - jeu) / 2.0

      # Dessiner le bas
      dessiner_tiroir(caisson, g, 0, h_bas)

      # Dessiner les tiroirs supérieurs
      2.times do |i|
        y = y_haut + i * (h_haut + jeu)
        dessiner_tiroir(caisson, g, y, h_haut)
      end

    else
      # ---------------- Sans Gola : bas → haut ----------------
      espace_haut = 4.mm
      h_haut1 = 200.mm
      h_haut2 = 200.mm
      jeu = 3.mm

      # Dessiner le tiroir bas = reste
      y_bas = 0
      h_bas = total - (espace_haut + h_haut1 + jeu + h_haut2 + jeu)
      dessiner_tiroir(caisson, g, y_bas, h_bas)

      # Dessiner 2e tiroir haut
      y2 = h_bas + jeu
      dessiner_tiroir(caisson, g, y2, h_haut2)

      # Dessiner 1er tiroir haut
      y1 = y2 + h_haut2 + jeu
      dessiner_tiroir(caisson, g, y1, h_haut1)
    end
  end


  def self.dessiner_bas_four(c, g)
    h_tiroir = 120.mm
    z = 0 # bas du meuble

    dessiner_tiroir(c, g, z, h_tiroir)
  end
  def self.dessiner_joue_finition(c, g,surcote,couvre,x0)
    case c.style
    when :moderne
      joue_moderne(c, g,surcote,couvre,x0)
    when :rustique
      joue_rustique(c, g,surcote,couvre,x0)
    else
      joue_moderne(c, g,surcote,couvre,x0) # style par défaut
    end
  end

  def self.joue_moderne(c, g,surcote,couvre,x0)
    ep = 18.mm
    h = @hauteur
    l = c.dims[:l]
    p = c.dims[:p]

    #x0=0
    face_ext = g.entities.add_face(
      [x0,        (-1)*couvre, 0],
      [x0,        p+surcote, 0],
      [x0,        p+surcote, h],
      [x0,        (-1)*couvre, h]
    )
    face_ext.pushpull(ep)
  end

  def self.joue_rustique(c, g,surcote,couvre,x0)
    ep    = 18.mm
    cadre = 60.mm
    h = @hauteur
    p = c.dims[:p]
    #x0 = 0 # position de la joue (à gauche du caisson)

    face_ext = g.entities.add_face(
      [x0,        (-1)*couvre, 0],
      [x0,        p+surcote, 0],
      [x0,        p+surcote, h],
      [x0,        (-1)*couvre, h]
    )
    face_ext.pushpull(ep)
    face_int = g.entities.add_face(
      [x0 + ep, cadre-couvre,        cadre],
      [x0 + ep, p+surcote - cadre,    cadre],
      [x0 + ep, p+surcote - cadre,    h - cadre],
      [x0 + ep, cadre-couvre,        h - cadre]
    )
    face_int.pushpull(-8.mm)
  end
  #joue de finition ar
  def self.dessiner_joue_finition_AR(c, g,x0)
    case c.style
    when :moderne
      joue_moderne_ar(c, g,x0)
    when :rustique
      joue_rustique_ar(c, g,x0)
    else
      joue_moderne_ar(c, g,x0) # style par défaut
    end
  end

  def self.joue_moderne_ar(c, g,x0)
    ep = 18.mm
    h = @hauteur
    l = c.dims[:l]
    p = c.dims[:p]

    #x0=0
    face_ext = g.entities.add_face(
      [x0,p, 0],
      [l ,p, 0],
      [l ,p, h],
      [x0,p, h]
    )
    face_ext.pushpull(ep)
  end

  def self.joue_rustique_ar(c, g,x0)
    ep    = 18.mm
    cadre = 60.mm
    h = @hauteur
    p = c.dims[:p]
    l = c.dims[:l]
    #x0 = 0 # position de la joue (à gauche du caisson)

    face_ext = g.entities.add_face(
      [x0,p, 0],
      [l ,p, 0],
      [l ,p, h],
      [x0,p, h]
    )
    face_ext.pushpull(ep)
    face_int = g.entities.add_face(
      [x0+ cadre,  p,    cadre],
      [l -cadre , p,    cadre],
      [l -cadre , p,    h - cadre],
      [x0+ cadre ,  p,    h - cadre]
    )
    face_int.pushpull(-8.mm)
  end

  # ======================================================
  # FACADE TIROIR (STYLE GLOBAL)
  # ======================================================
  def self.dessiner_tiroir(c, g, z, hauteur)
    case c.style
    when :moderne
      tiroir_plane(c, g, z, hauteur)
    when :rustique
      tiroir_moulure(c, g, z, hauteur)
    end
  end

  def self.tiroir_plane(c, g, z, h)
    face = g.entities.add_face(
      [JEU, 0, z],
      [c.dims[:l] - JEU, 0, z ],
      [c.dims[:l] - JEU, 0, z + h],
      [JEU, 0, z + h ]
    )
    face.pushpull(EPAISSEUR_FACADE) if face
  end

  def self.tiroir_moulure(c, g, z, h)
    ep = EPAISSEUR_FACADE
    cadre = [60.mm, (h / 2) - 2.mm].min

    gf = g.entities.add_group
    e  = gf.entities

    # ---------------- FACADE EXTERIEURE ----------------
    face_ext = e.add_face(
      [0, 0, z],
      [c.dims[:l], 0, z],
      [c.dims[:l], 0, z + h],
      [0, 0, z + h]
    )
    face_ext.set_attribute("CAISSON", "role", "facade")  # ← mettre avant pushpull
    face_ext.pushpull(ep)

    # ---------------- PANNEAU CENTRAL ----------------
    y_int = -ep
    face_int = e.add_face(
      [cadre, y_int, z + cadre],
      [c.dims[:l] - cadre, y_int, z + cadre],
      [c.dims[:l] - cadre, y_int, z + h - cadre],
      [cadre, y_int, z + h - cadre]
    )
    face_int.set_attribute("CAISSON", "role", "facade")  # ← mettre avant pushpull
    face_int.pushpull(-8.mm)

    # ---------------- POSITION FINALE ----------------
    gf.transform!(Geom::Transformation.translation([0, 0, 0]))
  end


  # ======================================================
  # PORTES (INCHANGÉ)
  # ======================================================
  def self.dessiner_porte(c, g, x, largeur,y,hauteur)
    case c.style
    when :moderne
      porte_plane(c, g, x, largeur,y,hauteur)
    when :rustique
      porte_mouluree(c, g, x, largeur,y,hauteur)
    end
  end

  def self.porte_plane(c, g, x, largeur,y,hauteur)
    h=hauteur
    face = g.entities.add_face(
      [x + JEU, 0, y],
      [x + largeur - JEU, 0, y],
      [x + largeur - JEU, 0, h],
      [x + JEU, 0, h]
    )
    face.pushpull(EPAISSEUR_FACADE) if face
  end

  def self.porte_mouluree(c, g, x, largeur,y,hauteur)
    cadre = 60.mm
    h=hauteur
    face_ext = g.entities.add_face(
      [x, -EPAISSEUR_FACADE, y],
      [x + largeur, -EPAISSEUR_FACADE, y],
      [x + largeur, -EPAISSEUR_FACADE,h],
      [x, -EPAISSEUR_FACADE,h]
    )
    face_ext.pushpull(-EPAISSEUR_FACADE)

    face_int = g.entities.add_face(
      [x + cadre, -EPAISSEUR_FACADE, y+cadre],
      [x + largeur - cadre, -EPAISSEUR_FACADE, y+cadre],
      [x + largeur - cadre, -EPAISSEUR_FACADE, h - cadre],
      [x + cadre, -EPAISSEUR_FACADE, h - cadre]
    )
    face_int.pushpull(-8.mm)
  end
  #****************dessine porte vitrée******
  # ======================================================
  # 🔹 OUTILS MATERIAUX
  # ======================================================
  def self.get_material(name, color, alpha = 1.0)
    model = Sketchup.active_model
    mats = model.materials
    mat = mats[name]
    return mat if mat

    mat = mats.add(name)
    mat.color = color
    mat.alpha = alpha
    mat
  end

  # ======================================================
  # 🔹 PORTES VITRÉES
  # ======================================================
  def self.dessiner_porte_vitree(c, g, x, largeur,y,hauteur)
    h     = hauteur
    ep    = 18.mm
    cadre = 40.mm
    ep_verre = 6.mm

    verre = self.get_material("verre", [200,220,230], 0.25)

    # Cadre extérieur
    face_ext = g.entities.add_face([x,0,y],
                                   [x+largeur,0,y],
                                   [x+largeur,0,h],
                                   [x,0,h])
    face_ext.pushpull(ep) if face_ext

    # Vide intérieur
    face_trou = g.entities.add_face([x+cadre,-ep,cadre+y],
                                    [x+largeur-cadre,-ep,cadre+y],
                                    [x+largeur-cadre,-ep,h-cadre],
                                    [x+cadre,-ep,h-cadre])
    face_trou.pushpull(-ep) if face_trou

    # Vitrage
    y_vitre = -(ep - ep_verre)/2
    face_vitre = g.entities.add_face([x+cadre,y_vitre,cadre+y],
                                     [x+largeur-cadre,y_vitre,cadre+y],
                                     [x+largeur-cadre,y_vitre,h-cadre],
                                     [x+cadre,y_vitre,h-cadre])
    if face_vitre
      face_vitre.material = verre
      face_vitre.back_material = verre
      face_vitre.set_attribute("CAISSON", "role", "vitre")
      extrusion_v = face_vitre.pushpull(ep_verre)
      extrusion_v.faces.each { |f| f.material = verre; f.back_material = verre } if extrusion_v.respond_to?(:faces)
    end
  end
  def self.dessiner_porte_grille(c, g, x, largeur,y,hauteur)
    h     = hauteur
    cadre = 30.mm
    h0=cadre
    vide=(h-4*h0)/3
    h1=h0+vide
    h2=h1+h0
    h3=h2+vide
    h4=h3+h0
    h5=h4+vide
    ep    = 18.mm
    ep_verre = 6.mm

    verre = self.get_material("verre", [200,220,230], 0.25)

    # Cadre extérieur
    face_ext = g.entities.add_face([x,0,y],
                                   [x+largeur,0,y],
                                   [x+largeur,0,h],
                                   [x,0,h])
    face_ext.pushpull(ep) if face_ext

    # Vide intérieur
    face_trou = g.entities.add_face([x+cadre,-ep,h0],
                                    [x+largeur-cadre,-ep,h0],
                                    [x+largeur-cadre,-ep,h1],
                                    [x+cadre,-ep,h1])
    face_trou.pushpull(-ep) if face_trou
    face_trou = g.entities.add_face([x+cadre,-ep,h2],
                                    [x+largeur-cadre,-ep,h2],
                                    [x+largeur-cadre,-ep,h3],
                                    [x+cadre,-ep,h3])
    face_trou.pushpull(-ep) if face_trou
    face_trou = g.entities.add_face([x+cadre,-ep,h4],
                                    [x+largeur-cadre,-ep,h4],
                                    [x+largeur-cadre,-ep,h5],
                                    [x+cadre,-ep,h5])
    face_trou.pushpull(-ep) if face_trou

    # Vitrage
    y_vitre = -(ep - ep_verre)/2
    face_vitre = g.entities.add_face([x+cadre,y_vitre,cadre],
                                     [x+largeur-cadre,y_vitre,cadre],
                                     [x+largeur-cadre,y_vitre,h-cadre],
                                     [x+cadre,y_vitre,h-cadre])
    if face_vitre
      face_vitre.material = verre
      face_vitre.back_material = verre
      face_vitre.set_attribute("CAISSON", "role", "vitre")
      extrusion_v = face_vitre.pushpull(ep_verre)
      extrusion_v.faces.each { |f| f.material = verre; f.back_material = verre } if extrusion_v.respond_to?(:faces)
    end

  end
  def self.dessiner_porte_grille8(c, g, x, largeur, y, hauteur)
    h      = hauteur
    cadre  = 30.mm
    ep     = 18.mm
    ep_verre = 6.mm

    nb_carreaux = 4
    nb_traverses = nb_carreaux + 1
    vide = (h - nb_traverses * cadre) / nb_carreaux

    verre = self.get_material("verre", [200,220,230], 0.25)

    # Cadre extérieur
    face_ext = g.entities.add_face([x,0,y],
                                   [x+largeur,0,y],
                                   [x+largeur,0,h],
                                   [x,0,h])
    face_ext.pushpull(ep) if face_ext

    # Vide intérieur = 4 carreaux
    nb_carreaux.times do |i|
      # Décalage Y inutile ici
      z0 = cadre + i * (vide + cadre)
      z1 = z0 + vide

      # créer la face dans le même plan Y=0 que le cadre
      face_trou = g.entities.add_face(
        [x+cadre, 0, z0],
        [x+largeur-cadre, 0, z0],
        [x+largeur-cadre, 0, z1],
        [x+cadre, 0, z1]
      )
      # pushpull vers l’arrière pour creuser
      face_trou.pushpull(-ep) if face_trou
    end


    # Vitrage
    y_vitre = -(ep - ep_verre)/2
    face_vitre = g.entities.add_face([x+cadre,y_vitre,cadre],
                                     [x+largeur-cadre,y_vitre,cadre],
                                     [x+largeur-cadre,y_vitre,h-cadre],
                                     [x+cadre,y_vitre,h-cadre])
    if face_vitre
      face_vitre.material = verre
      face_vitre.back_material = verre
      face_vitre.set_attribute("CAISSON", "role", "vitre")
      extrusion_v = face_vitre.pushpull(ep_verre)
      extrusion_v.faces.each { |f| f.material = verre; f.back_material = verre } if extrusion_v.respond_to?(:faces)
    end
  end

  def self.dessiner_porte_grille8_double(c, g, x, largeur,y,hauteur)
    h = hauteur
    cadre = 30.mm
    vide_h=(largeur-3*cadre)/2
    h      = hauteur
    cadre  = 30.mm
    ep     = 18.mm
    ep_verre = 6.mm

    nb_carreaux = 4
    nb_traverses = nb_carreaux + 1
    vide = (h - nb_traverses * cadre) / nb_carreaux

    verre = self.get_material("verre", [200,220,230], 0.25)

    # Cadre extérieur
    face_ext = g.entities.add_face([x,0,y],
                                   [x+largeur,0,y],
                                   [x+largeur,0,h],
                                   [x,0,h])
    face_ext.pushpull(ep) if face_ext

    # Vide intérieur = 4 carreaux
    nb_carreaux.times do |i|
      # Décalage Y inutile ici
      z0 = cadre + i * (vide + cadre)
      z1 = z0 + vide

      # créer la face dans le même plan Y=0 que le cadre
      face_trou = g.entities.add_face(
        [x+cadre, 0, z0],
        [x+cadre+vide_h, 0, z0],
        [x+cadre+vide_h, 0, z1],
        [x+cadre, 0, z1]
      )
      # pushpull vers l’arrière pour creuser
      face_trou.pushpull(-ep) if face_trou
      # créer la face dans le même plan Y=0 que le cadre
      face_trou = g.entities.add_face(
        [x+2*cadre+vide_h, 0, z0],
        [x+largeur-cadre, 0, z0],
        [x+largeur-cadre, 0, z1],
        [x+2*cadre+vide_h, 0, z1]
      )
      # pushpull vers l’arrière pour creuser
      face_trou.pushpull(-ep) if face_trou
    end


    # Vitrage
    y_vitre = -(ep - ep_verre)/2
    face_vitre = g.entities.add_face([x+cadre,y_vitre,cadre],
                                     [x+largeur-cadre,y_vitre,cadre],
                                     [x+largeur-cadre,y_vitre,h-cadre],
                                     [x+cadre,y_vitre,h-cadre])
    if face_vitre
      face_vitre.material = verre
      face_vitre.back_material = verre
      face_vitre.set_attribute("CAISSON", "role", "vitre")
      extrusion_v = face_vitre.pushpull(ep_verre)
      extrusion_v.faces.each { |f| f.material = verre; f.back_material = verre } if extrusion_v.respond_to?(:faces)
    end
  end
  # ======================================================
  # 🔹 PORTES
  # endALUMINIUM NOIR + VERRE FUMÉ
  # ======================================================
  def self.dessiner_porte_aluminium(c, g, x, largeur,y,hauteur)
    h = hauteur
    ep = 18.mm
    cadre_al = 18.mm
    ep_verre = 6.mm

    alu   = self.get_material("alu_noir", [20,20,20], 1.0)
    verre = self.get_material("verre_fume", [20,20,20], 0.3)

    # Cadre aluminium
    face_alu = g.entities.add_face([x,0,y],
                                   [x+largeur,0,y],
                                   [x+largeur,0,h],
                                   [x,0,h])
    if face_alu
      face_alu.material = alu
      face_alu.back_material = alu
      face_alu.set_attribute("CAISSON", "role", "vitre")
      extrusion = face_alu.pushpull(ep)
      extrusion.faces.each { |f| f.material = alu; f.back_material = alu } if extrusion.respond_to?(:faces)
    end

    # Vide intérieur
    face_trou = g.entities.add_face([x+cadre_al,-ep,cadre_al+y],
                                    [x+largeur-cadre_al,-ep,cadre_al+y],
                                    [x+largeur-cadre_al,-ep,h-cadre_al],
                                    [x+cadre_al,-ep,h-cadre_al])
    face_trou.pushpull(-ep) if face_trou

    # Vitrage
    y_vitre = -(ep - ep_verre)/2
    face_vitre = g.entities.add_face([x+cadre_al,y_vitre,cadre_al+y],
                                     [x+largeur-cadre_al,y_vitre,cadre_al+y],
                                     [x+largeur-cadre_al,y_vitre,h-cadre_al],
                                     [x+cadre_al,y_vitre,h-cadre_al])
    if face_vitre
      face_vitre.material = verre
      face_vitre.back_material = verre
      face_vitre.set_attribute("CAISSON", "role", "vitre")
      extrusion_v = face_vitre.pushpull(ep_verre)
      extrusion_v.faces.each { |f| f.material = verre; f.back_material = verre } if extrusion_v.respond_to?(:faces)
    end
  end
  def self.dessiner_lumiere(caisson, g,hauteur,x0,largeur)
    h = hauteur
    l=  largeur
    ep = 18.mm
    lumiere = self.get_material("lumiere", [255,255,255], 1.0)
    # lumiere gauche
    face_lum_g = g.entities.add_face([x0+ep, 60.mm, 18.mm],
                                     [x0+ep, 80.mm, 18.mm],
                                     [x0+ep, 80.mm, h-18.mm],
                                     [x0+ep, 60.mm, h-18.mm])
    if face_lum_g
      face_lum_g.material = lumiere
      face_lum_g.back_material = lumiere
      face_lum_g.set_attribute("CAISSON", "role", "vitre")
      extrusion = face_lum_g.pushpull(5.mm)
      extrusion.faces.each { |f| f.material = lumiere; f.back_material = lumiere } if extrusion.respond_to?(:faces)
    end

    face_lum_d = g.entities.add_face([l-ep, 60.mm, 18.mm],
                                     [l-ep, 80.mm, 18.mm],
                                     [l-ep, 80.mm, h-18.mm],
                                     [l-ep, 60.mm, h-18.mm])
    if face_lum_d
      face_lum_d.material = lumiere
      face_lum_d.back_material = lumiere
      face_lum_d.set_attribute("CAISSON", "role", "vitre")
      extrusion = face_lum_d.pushpull(-5.mm)
      extrusion.faces.each { |f| f.material = lumiere; f.back_material = lumiere } if extrusion.respond_to?(:faces)
    end

  end
  def self.creer_corriere(g, position_x:, hauteur:, epaisseur: 18.mm, largeur: 78.mm, sens:)
    h  = hauteur
    ep = epaisseur
    l  = largeur

    # ── Face avant ──
    face = g.entities.add_face(
      [position_x,      -ep, 0],
      [position_x + l,  -ep, 0],
      [position_x + l,  -ep, h],
      [position_x,      -ep, h]
    )
    face.pushpull(-ep) if face

    # ── Retour cornière ──
    case sens
    when :gauche
      face = g.entities.add_face(
        [position_x,     -ep, 0],
        [position_x,     -l,  0],
        [position_x,     -l,  h],
        [position_x,     -ep, h]
      )
    when :droite
      face = g.entities.add_face(
        [position_x + 60.mm, -ep, 0],
        [position_x + 60.mm, -l,  0],
        [position_x + 60.mm, -l,  h],
        [position_x + 60.mm, -ep, h]
      )
    end

    face.pushpull(-ep) if face
  end

  def self.dessiner_cadre_h(caisson, g, l0, largeur_caisson,p,h_cadre=50.mm)
    ep=18.mm

    # ── Face avant ──
    face = g.entities.add_face(
      [l0 , -ep-42.mm, 0],
      [l0 + largeur_caisson, -ep-42.mm, 0],
      [l0 + largeur_caisson, -ep-42.mm, h_cadre],
      [l0 , -ep-42.mm, h_cadre]
    )
    face.pushpull(-ep) if face
    # ── cote gauche ──
    face = g.entities.add_face(
      [l0 , -42.mm, 0],
      [l0 , p, 0],
      [l0 , p, h_cadre],
      [l0 , -42.mm, h_cadre]
    )
    face.pushpull(-ep) if face
    # ── cote droite ──
    face = g.entities.add_face(
      [largeur_caisson-ep , -42.mm, 0],
      [largeur_caisson-ep , p, 0],
      [largeur_caisson-ep , p, h_cadre],
      [largeur_caisson-ep , -42.mm, h_cadre]
    )
    face.pushpull(-ep) if face

    # ── bande fixation_av ──
    face = g.entities.add_face(
      [ep,                 -42.mm, h_cadre],
      [largeur_caisson-ep, -42.mm, h_cadre],
      [largeur_caisson-ep,  58.mm, h_cadre],
      [ep,                  58.mm, h_cadre]
    )
    face.pushpull(-ep) if face

    # ── bande fixation_ar ──
    face = g.entities.add_face(
      [ep,                 p-100.mm, h_cadre],
      [largeur_caisson-ep, p-100.mm, h_cadre],
      [largeur_caisson-ep,  p, h_cadre],
      [ep,                  p, h_cadre]
    )
    face.pushpull(-ep) if face

  end
  def self.dessiner_Niche(c, g)

    # ===============================
    # DIMENSIONS
    # ===============================
    l  = c.dims[:l]
    p  = 300.mm
    h  = c.dims[:h]
    ep = 18.mm
    y_fond = p - 2*ep   # profondeur intérieure réelle
    # ===============================
    # NOMBRE D'ÉTAGÈRES
    # ===============================
    nb_etagere =
      case c.type
      when "Niche_B"         then 2
      when "Niche_H"         then 2
      when "dNiche_H"        then 0
      when "colonne niche"   then 4
      else 0
      end

    ents = g.entities

    # ===============================
    # JOUE GAUCHE
    # ===============================
    face = ents.add_face([ep,0,0],
                         [ep,p,0],
                         [ep,p,h],
                         [ep,0,h])
    face.pushpull(-ep)

    # ===============================
    # JOUE DROITE
    # ===============================
    face = ents.add_face([l-ep,0,0],
                         [l-ep,p,0],
                         [l-ep,p,h],
                         [l-ep,0,h])
    face.pushpull(ep)

    # ===============================
    # SOCLE
    # ===============================
    face = ents.add_face([ep  ,0,0],
                         [l-ep,0,0],
                         [l-ep,y_fond,0],
                         [ep  ,y_fond,0])
    face.pushpull(-ep)

    # ===============================
    # TOIT
    # ===============================
    face = ents.add_face([ep   ,0,h],
                         [l-ep ,0,h],
                         [l-ep ,y_fond,h],
                         [ep   ,y_fond,h])
    face.pushpull(-ep)

    # ===============================
    # Fond (reculé de 18mm réel)
    # ===============================


    face = ents.add_face(
      [ep,     y_fond, 0],
      [l - ep, y_fond, 0],
      [l - ep, y_fond, h],
      [ep,     y_fond, h]
    )
    face.reverse! if face.normal.y < 0
    face.pushpull(ep)

    # ===============================
    # ETAGERES
    # ===============================
    if nb_etagere > 0
      espace = (h - ep) / (nb_etagere + 1)

      (1..nb_etagere).each do |i|
        z = espace * i

        face = ents.add_face( [ep    , 0, z],
                              [l - ep, 0, z],
                              [l - ep, p - 2*ep, z],
                              [ep    , p - 2*ep, z])
        face.pushpull(ep)
      end
    end

  end

  def self.dessiner_coin_cafe(caisson, g, l, p, h)

    # ===============================
    # DIMENSIONS
    # ===============================
    ep = 18.mm
    y_fond = p - 2 * ep   # profondeur intérieure réelle

    ents = g.entities

    # ===============================
    # JOUE GAUCHE
    # ===============================
    face = ents.add_face(
      [ep, 0, 0],
      [ep, p, 0],
      [ep, p, h],
      [ep, 0, h]
    )
    face.reverse! if face.normal.x > 0
    face.pushpull(ep)

    # ===============================
    # JOUE DROITE
    # ===============================
    face = ents.add_face(
      [l - ep, 0, 0],
      [l - ep, p, 0],
      [l - ep, p, h],
      [l - ep, 0, h]
    )
    face.reverse! if face.normal.x < 0
    face.pushpull(ep)

    # ===============================
    # SOCLE
    # ===============================
    face = ents.add_face(
      [ep, 0, 0],
      [l - ep, 0, 0],
      [l - ep, y_fond, 0],
      [ep, y_fond, 0]
    )
    face.reverse! if face.normal.z > 0
    face.pushpull(-ep)

    # ===============================
    # TOIT
    # ===============================
    face = ents.add_face(
      [ep, 0, h],
      [l - ep, 0, h],
      [l - ep, y_fond, h],
      [ep, y_fond, h]
    )
    face.reverse! if face.normal.z < 0
    face.pushpull(-ep)

    # ===============================
    # FOND (reculé de 18 mm réel)
    # ===============================
    face = ents.add_face(
      [ep,     y_fond, 0],
      [l - ep, y_fond, 0],
      [l - ep, y_fond, h],
      [ep,     y_fond, h]
    )
    face.reverse! if face.normal.y < 0
    face.pushpull(ep)

    # ===============================
    # ETAGERES
    # ===============================

    # ETAGERE 1
    face = ents.add_face(
      [ep,      282.mm, 518.mm],
      [l - ep,  282.mm, 518.mm],
      [l - ep,  y_fond+ep, 518.mm],
      [ep,      y_fond+ep, 518.mm]
    )
    face.pushpull(ep)

    # ETAGERE 2
    face = ents.add_face(
      [ep,      282.mm, 736.mm],
      [l - ep,  282.mm, 736.mm],
      [l - ep,  y_fond+ep, 736.mm],
      [ep,      y_fond+ep, 736.mm]
    )
    face.pushpull(ep)

    # sep vg
    face = ents.add_face(
      [ep, 282.mm, h - 198.mm],
      [ep, y_fond+ep, h - 198.mm],
      [ep, y_fond+ep, h - 18.mm],
      [ep, 282.mm, h - 18.mm]
    )
    face.reverse! if face.normal.x > 0
    face.pushpull(-ep)

    # sep vd
    face = ents.add_face(
      [l - 2*ep, 282.mm, h - 198.mm],
      [l - 2*ep, y_fond+ep, h - 198.mm],
      [l - 2*ep, y_fond+ep, h - 18.mm],
      [l - 2*ep, 282.mm, h - 18.mm]
    )
    face.reverse! if face.normal.x < 0
    face.pushpull(ep)

    # sep vg int
    v = (l-90.mm)/4   # vide entre séparations (à adapter)

    (1..3).each do |i|
      x = i * (ep + v)

      face = ents.add_face(
        [x, 282.mm, h - 180.mm],
        [x, y_fond+ep , h - 180.mm],
        [x, y_fond+ep , h - 36.mm],
        [x, 282.mm, h - 36.mm]
      )

      next unless face

      face.reverse! if face.normal.x > 0
      face.pushpull(-ep)
    end

    # ETAGERE 3
    face = ents.add_face(
      [2 * ep,      282.mm, h - 180.mm],
      [l - 2 * ep,  282.mm, h - 180.mm],
      [l - 2 * ep,  y_fond+ep, h - 180.mm],
      [2 * ep,      y_fond+ep, h - 180.mm]
    )
    face.pushpull(-ep)

    # ETAGERE 4
    face = ents.add_face(
      [2 * ep,      282.mm, h - 18.mm],
      [l - 2 * ep,  282.mm, h - 18.mm],
      [l - 2 * ep,  y_fond+ep, h - 18.mm],
      [2 * ep,      y_fond+ep, h - 18.mm]
    )
    face.pushpull(-ep)

  end

end

# =========================================
# Classe AccessoireBuilder
# =========================================
class AccessoireBuilder
  BASE = "C:/Users/pc/Documents/SketchUp/accessoire/".freeze

  FILES = {
    classique: {
      poignee_haut: "poignee_class_haut.skp",
      poignee_bas:  "poignee_class_bas.skp"
    },
    moderne: {
      poignee: "poignee_modern.skp"
    }
  }.freeze

  # =====================================================
  # Ajouter accessoire
  # =====================================================
  def self.ajouter(c, g)
    case c.accessoire
    when :poignee
      ajouter_poignee(c, g)
    when :gola
      ajouter_gola(c, g)
    when :push
      return
    end
  end

  # =====================================================
  # POIGNÉES (vraies poignées selon style/famille)
  # =====================================================
  def self.ajouter_poignee(c, g)
    style = $CUISINE_STYLE || :moderne
    positions = positions_poignee(c)
    return if positions.empty?

    positions.each do |pos|
      fichier = case style
                when :rustique
                  if ["meuble bas","meuble ilot", "armoire"].include?(c.famille.downcase)
                    FILES[:classique][:poignee_bas]
                  else
                    FILES[:classique][:poignee_haut]
                  end
                else
                  FILES[:moderne][:poignee]
                end
      importer_poignee_a_position(g, fichier, pos)
    end
  end

  # =====================================================
  # Importer un SKP à une position donnée
  # =====================================================
  def self.importer_poignee_a_position(grp, fichier, pos)
    chemin = File.join(BASE, fichier)
    unless File.exist?(chemin)
      UI.messagebox("Fichier introuvable : #{fichier}")
      return
    end

    model = Sketchup.active_model
    defn  = model.definitions.load(chemin)
    return unless defn

    point = Geom::Point3d.new(pos[0], pos[1], pos[2])
    tr = Geom::Transformation.new(point)
    inst  = grp.entities.add_instance(defn, tr)
    inst.name = "Poignee_#{fichier}"
    puts "Poignée ajoutée : #{inst.name} à #{pos.inspect}"
  end
  def self.dec_GD_pour(c)
    style   = $CUISINE_STYLE || :moderne
    famille = c.famille.to_s.downcase

    case style
    when :rustique
      case famille
      when "meuble bas","meuble ilot", "armoire"
        115.mm
      else
        40.mm
      end

    when :moderne
      126.mm
    else
      40.mm # fallback sécurité
    end
  end

  # =====================================================
  # Calcul des positions logiques des cylindres (temporaires)
  # =====================================================
  def self.positions_poignee(c)
    l = c.dims[:l]
    h = c.dims[:h]
    dec_GD = dec_GD_pour(c)
    ep=18.mm
    # Normalisation
    famille = c.famille.to_s.strip.downcase
    type    = c.type.to_s.strip.downcase
    # ---------------- EXCLUSIONS ----------------
    # types pour lesquels on ne veut pas de poignées
    if ["joue_finition_bas","joue_finition_basi","fileur_bas","fileur_basi",
        "joue_finition_haut","fileur_haut","joue_finition_armoire_g","joue_finition_armoire_p",
        "fileur_ar","djoue_finition_haut_2","dfileur_haut_2","bas_four","bas_fouri","1hal","d1hal",
        "2hal","d2hal","niche_b","niche_bi","niche_h","colonne niche","dniche_h","1hhotte","hotte classique","armoire vitree",
        "lave_linge","lave_vaisselle","lave_lingei","lave_vaissellei","dhaut_angle_gal","dhaut_angle_dal","d2hp_angle_gal","d2hp_angle_dal",
        "hotte decorative","2hhotte","d1hv","joue_finition_basar_i","1pral1pral","1pr1pral","coin_cafe","fileur_haut_ref","joue_finition_ref","d3hal"].include?(type)
      return []   # juste les poignées → le reste du caisson est toujours dessiné ailleurs
    end

    positions = []
    puts "🔹 dans accessoire ****************famille  : #{famille}"
    puts "🔹 dans accessoire ****************type  : #{type}"
    # ---------------- MEUBLES BAS ----------------
    if famille == "meuble bas"|| famille == "meuble ilot"
      case type
      when "1p","porte_bouteille","porte_pain","1pi","porte_bouteillei","porte_paini"
        z = h - 30.mm #cadre 60  au centre de poignée et centre cadre
        x = case c.ferrage
            when :centree  then l / 2
            when :gauche   then dec_GD
            when :droite   then l - dec_GD
            else l / 2
            end
        positions << [x, -ep, z]

      when "1p1t","1p1ti"
        x = case c.ferrage
            when :centree  then l / 2
            when :gauche   then dec_GD
            when :droite   then l - dec_GD
            else l / 2
            end
        z1 = h - 75.mm #cadre 60  au centre de poignée et centre cadre
        z2 = h - 180.mm #cadre 60  au centre de poignée et centre cadre

        positions << [x, -ep, z1]
        positions << [x, -ep, z2]
      when "2p1t","2p1ti"
        z = h - 180.mm #cadre 60
        positions << [(l / 2)-dec_GD, -30.mm, z]  # gauche
        positions << [(l / 2)+dec_GD, -30.mm, z]  # droite
        z1 = h - 75.mm
        positions << [(l / 2), -ep, z1]

      when "2p", "bas_evier","2pi", "bas_evieri"
        z = h - 30.mm  # cadre 60

        case c.ferrage
        when :centree
          # 🔹 poignées centrées sur chaque porte
          positions << [l / 4, -ep, z]   # porte gauche
          positions << [(3.0 / 4) * l, -ep, z]  # porte droite

        when :gauche, :droite
          # 🔹 poignées symétriques par rapport au caisson
          positions << [(l / 2) - dec_GD, -ep, z]
          positions << [(l / 2) + dec_GD, -ep, z]

        else
          # sécurité
          positions << [l / 4, -ep, z]
          positions << [(3.0 / 4) * l, -ep, z]
        end

      when /t|c/  # 1T2C, 2C, 3T
        type_norm = type.downcase

        # Définir nombre de poignées et hauteurs par type
        tiroirs = {
          "2t1c" => { nb: 3, hauteurs: [h - 30.mm, h - 230.mm, h - 430.mm] },
          "2c"   => { nb: 2, hauteurs: [h - 30.mm, (h/2) - 30.mm] },
          "3t"   => { nb: 3, hauteurs: [h - 30.mm, (2.0/3)*h - 30.mm, (1.0/3)*h - 30.mm] },
          "2t1ci" => { nb: 3, hauteurs: [h - 30.mm, h - 230.mm, h - 430.mm] },
          "2ci"   => { nb: 2, hauteurs: [h - 30.mm, (h/2) - 30.mm] },
          "3ti"   => { nb: 3, hauteurs: [h - 30.mm, (2.0/3)*h - 30.mm, (1.0/3)*h - 30.mm] }
        }

        config = tiroirs[type_norm] || { nb: 1, hauteurs: [h - 30.mm] }
        n = config[:nb]
        hauteurs = config[:hauteurs]

        (1..n).each do |i|
          x = l/2  # répartir uniformément horizontalement
          z = hauteurs[i - 1]   # hauteur spécifique pour ce tiroir
          positions << [x, -ep, z]
        end


      when "bas_angle_g", "bas_angle_d","bas_angle_gi", "bas_angle_di"
        z = h - 30.mm
        x =
          case type
          when "bas_angle_g","bas_angle_gi"
            case c.ferrage
            when :gauche
              l-dec_GD          # extérieur gauche
            when :droite
              l-dec_GD       # intérieur
            else
              (l-508.mm)/ 2+508.mm
            end
          when "bas_angle_d","bas_angle_di"
            case c.ferrage
            when :droite
              (l-508.mm)/ 2    # extérieur droit
            when :gauche
              dec_GD          # intérieur
            else
              (l-508.mm)/ 2
            end
          end
        positions << [x, -ep, z]
      else
        # fallback
        positions << [l / 2, -ep, h / 2]
      end
    end

    # ---------------- MEUBLES HAUT ----------------
    if ["meuble haut", "meuble haut2"].include?(famille.to_s.downcase)
      case type
      when "1h","1hv","d1hvp","d1hp","haut_ref","1hvg","1hvg4","1hvg4d","d1h"
        z = 20.mm #cadre 60  au centre de poignée et centre cadre
        x = case c.ferrage
            when :centree  then l / 2
            when :gauche   then dec_GD
            when :droite   then l - dec_GD
            else l / 2
            end
        positions << [x, -ep, z]

      when "2h","2hv","2hvg","2hvg4","2hvg4d","d2hvp","d2hp","d2h","d2hal", "d2hv"
        z = 20.mm #cadre 60
        positions << [(l / 2)-dec_GD, -ep, z]  # gauche
        positions << [(l / 2)+dec_GD, -ep, z]  # droite
      when "d3h","d3hal"
        z = 20.mm #cadre 60
        positions << [(l / 6), -ep, z]
        positions << [l/2, -ep, z]
        positions << [5*l/6 , -ep, z]

      when "1pr1pr","1pr1prv"
        positions << [l / 2, -ep, 20.mm]
        positions << [l / 2, -ep, h/2 + 20.mm]
      when "1pr1pr","1pr1prv"
        positions << [l / 2, -ep, 20.mm]
        positions << [l / 2, -ep, h/2 + 20.mm]

      when "haut_angle_g", "haut_angle_d","d2hp_angle_g",
        "h_angle_g1pr1pr", "h_angle_d1pr1pr","d2hp_angle_d",
        "h_angle_g1pr1prv", "h_angle_d1pr1prv","dhaut_angle_g","dhaut_angle_d"
        z = 20.mm
        x =
          if type.include?("_g")
            case c.ferrage
            when :centree  then (l - 348.mm) / 2 + 348.mm
            when :gauche   then (l - 348.mm) / 2 + 348.mm
            when :droite   then l - 30.mm
            else
              (l - 348.mm) / 2 + 348.mm
            end
          else
            case c.ferrage
            when :centree  then (l - 348.mm) / 2
            when :gauche   then 30.mm
            when :droite   then (l - 348.mm) / 2
            else
              (l - 348.mm) / 2
            end
          end
        if type == "haut_angle_g" || type == "haut_angle_d" || type ==  "d2hp_angle_g" || type == "d2hp_angle_d" || "dhaut_angle_g" || "dhaut_angle_d"
          positions << [x-dec_GD, -ep, z]
        else
          positions << [x, -ep, z]
          positions << [x, -ep, h / 2 + 20.mm]
        end

      end
    end

    # ---------------- ARMOIRES ----------------
    if famille == "armoire"
      case type
      when "armoire accessoire"
        z = h/2
        x = case c.ferrage
            when :centree then l / 2
            when :gauche  then 30.mm
            when :droite  then l - 30.mm
            else l / 2
            end
        positions << [x, -ep, z]

      when "armoire rangement"
        z1 = 720.mm - 30.mm
        z2 = 720.mm + 30.mm
        x = case c.ferrage
            when :centree then l / 2
            when :gauche  then dec_GD
            when :droite  then l - dec_GD
            else l / 2
            end
        positions << [x, -ep, z1]
        positions << [x, -ep, z2]
      when "armoire rangement p"
        z = h/2
        x = case c.ferrage
            when :centree then l / 2
            when :gauche  then dec_GD
            when :droite  then l - dec_GD
            else l / 2
            end
        positions << [x, -ep, z]

      when "armoire rangement 2p3t"
        z = 723.mm+30.mm
        z1=120.mm
        z2=360.mm
        z3=600.mm
        positions << [(l/2)-dec_GD, -ep, z]
        positions << [(l/2)+dec_GD, -ep, z]
        positions << [l/2, -ep, z1]
        positions << [l/2, -ep, z2]
        positions << [l/2, -ep, z3]
      when "armoire four+micro 2p3t"
        z = 1710.mm+30.mm
        z1=120.mm
        z2=360.mm
        z3=600.mm
        positions << [(l/2)-dec_GD, -ep, z]
        positions << [(l/2)+dec_GD, -ep, z]
        positions << [l/2, -ep, z1]
        positions << [l/2, -ep, z2]
        positions << [l/2, -ep, z3]
      when "armoire four+micro 2p2t"
        z = 1710.mm+30.mm
        z1 = 720.mm - 30.mm
        z2 = 360.mm - 30.mm
        positions << [(l/2)-dec_GD, -ep, z]
        positions << [(l/2)+dec_GD, -ep, z]
        positions << [l/2, -ep, z1]
        positions << [l/2, -ep, z2]
      when "armoire four"
        z1 = 720.mm - 30.mm
        z2 = 1312.mm + 30.mm
        x = case c.ferrage
            when :centree then l / 2
            when :gauche  then dec_GD
            when :droite  then l - dec_GD
            else l / 2
            end
        positions << [x, -ep, z1]
        positions << [x, -ep, z2]

      when "armoire four+micro"
        z1 = 720.mm - 30.mm
        z2 = 1710.mm + 30.mm
        x = case c.ferrage
            when :centree then l / 2
            when :gauche  then dec_GD
            when :droite  then l - dec_GD
            else l / 2
            end
        positions << [x, -ep, z1]
        positions << [x, -ep, z2]

      when "armoire rangement 2t"
        z1 = 720.mm - 30.mm
        z2 = 360.mm - 30.mm
        z3 = 720.mm + 30.mm
        x = case c.ferrage
            when :centree then l / 2
            when :gauche  then dec_GD
            when :droite  then l - dec_GD
            else l / 2
            end
        positions << [x, -ep, z1]
        positions << [x, -ep, z2]
        positions << [x, -ep, z3]

      when "armoire four 2t"
        z1 = 720.mm - 30.mm
        z2 = 360.mm - 30.mm
        z3 = 1312.mm + 30.mm
        x = case c.ferrage
            when :centree then l / 2
            when :gauche  then dec_GD
            when :droite  then l - dec_GD
            else l / 2
            end
        positions << [x, -ep, z1]
        positions << [x, -ep, z2]
        positions << [x, -ep, z3]

      when "armoire four+micro 2t"
        z1 = 720.mm - 30.mm
        z2 = 360.mm - 30.mm
        z3 = 1710.mm + 30.mm
        x = case c.ferrage
            when :centree then l / 2
            when :gauche  then dec_GD
            when :droite  then l - dec_GD
            else l / 2
            end
        positions << [x, -ep, z1]
        positions << [x, -ep, z2]
        positions << [x, -ep, z3]

      when "armoire rangement 2p"
        z1 = 720.mm - 30.mm
        z2 = 720.mm + 30.mm
        positions << [(l/2)-dec_GD, -ep, z1]
        positions << [(l/2)+dec_GD, -ep, z1]
        positions << [(l/2)-dec_GD, -ep, z2]
        positions << [(l/2)+dec_GD, -ep, z2]

      when "armoire four 2p"
        z1 = 720.mm - 30.mm
        z2 = 1312.mm + 30.mm
        positions << [(l/2)-dec_GD, -ep, z1]
        positions << [(l/2)+dec_GD, -ep, z1]
        positions << [(l/2)-dec_GD, -ep, z2]
        positions << [(l/2)+dec_GD, -ep, z2]

      when "armoire four+micro 2p"
        z1 = 720.mm - 30.mm
        z2 = 1710.mm + 30.mm
        positions << [(l/2)-dec_GD, -ep, z1]
        positions << [(l/2)+dec_GD, -ep, z1]
        positions << [(l/2)-dec_GD, -ep, z2]
        positions << [(l/2)+dec_GD, -ep, z2]
      when "armoire angle_g", "armoire angle_d","armoire angle_gb","armoire angle_db"
        z1 = 720.mm - 30.mm
        z2 = 720.mm + 30.mm
        x =
          case type
          when "armoire angle_g","armoire angle_gb"
            case c.ferrage
            when :gauche then l - dec_GD
            when :droite then l - dec_GD
            else (l - 508.mm)/2 + 508.mm
            end
          when "armoire angle_d","armoire angle_db"
            case c.ferrage
            when :droite then (l - 508.mm)/2
            when :gauche then dec_GD
            else (l - 508.mm)/2
            end
          end
        positions << [x, -ep, z1]
        positions << [x, -ep, z2]

      end

    end

    # fallback si vide
    positions << [l / 2, -ep, h / 2] if positions.empty?
    positions
  end

  def self.ajouter_gola(c, g)
    g_gola = g.entities.add_group
    g_gola.name = "GOLA"
    g_gola.set_attribute("CAISSON", "role", "gola")
    e = g_gola.entities

    h_gola = 40.mm   # hauteur standard de la Gola

    famille = c.famille.to_s.downcase
    type    = c.type.to_s.downcase
    hauteur_caisson = c.dims[:h]
    exclusions = [
      "armoire accessoire",
      "armoire vitree",
      "colonne niche",
      "fileur_ar",
      "joue_finition_armoire_g",
      "joue_finition_armoire_p"",
       lave_linge",
      "lave_vaisselle",
      "Niche_b",
      "lave_lingei",
      "lave_vaissellei",
      "Niche_bi",
      "joue_finition_basi",
      "joue_finition_bas",
      "fileur_basi",
      "fileur_bas",
      "armoire rangement p"

    ]
    # ---------------- Meuble bas : Gola en haut ----------------
    if famille == "meuble bas" && !exclusions.include?(type)
      z_top = hauteur_caisson
      face = e.add_face(
        [0, -5.mm, z_top - h_gola],
        [c.dims[:l], -5.mm, z_top - h_gola],
        [c.dims[:l], -5.mm, z_top],
        [0, -5.mm, z_top]
      )
      face.edges.each { |edge| edge.hidden = true if edge.line[1].parallel?(Z_AXIS); edge.soft = true; edge.smooth = true }
      face.pushpull(-5.mm)
    end
    # ---------------- Meuble ILOT : Gola  ----------------
    if famille == "meuble ilot" && !exclusions.include?(type)
      z_top = hauteur_caisson
      face = e.add_face(
        [0, -5.mm, z_top - h_gola],
        [c.dims[:l], -5.mm, z_top - h_gola],
        [c.dims[:l], -5.mm, z_top],
        [0, -5.mm, z_top]
      )
      face.edges.each { |edge| edge.hidden = true if edge.line[1].parallel?(Z_AXIS); edge.soft = true; edge.smooth = true }
      face.pushpull(-5.mm)
    end

    # ---------------- Armoire : Gola en haut ----------------

    if famille == "armoire" && !exclusions.include?(type)
      z_top = 720.mm
      face = e.add_face(
        [0, -5.mm, z_top - h_gola],
        [c.dims[:l], -5.mm, z_top - h_gola],
        [c.dims[:l], -5.mm, z_top],
        [0, -5.mm, z_top]
      )
      face.edges.each { |edge| edge.hidden = true if edge.line[1].parallel?(Z_AXIS); edge.soft = true; edge.smooth = true }
      face.pushpull(-5.mm)
    end

    # ---------------- Gola intermédiaire pour certains types ----------------
    if ["2c", "2t1c","2ci", "2t1ci", "armoire four+micro 2t", "armoire four 2t", "armoire rangement 2t"].include?(type)
      z_mid = 360.mm   # hauteur fixe pour la Gola intermédiaire
      face = e.add_face(
        [0, -5.mm, z_mid - h_gola],
        [c.dims[:l], -5.mm, z_mid - h_gola],
        [c.dims[:l], -5.mm, z_mid],
        [0, -5.mm, z_mid]
      )
      face.edges.each { |edge| edge.hidden = true if edge.line[1].parallel?(Z_AXIS); edge.soft = true; edge.smooth = true }
      face.pushpull(-5.mm)
    end
    if ["3t","3ti", "armoire rangement 2p3t"].include?(type)
      z_mid = 253.mm
      face = e.add_face(
        [0, -5.mm, z_mid - h_gola],
        [c.dims[:l], -5.mm, z_mid - h_gola],
        [c.dims[:l], -5.mm, z_mid],
        [0, -5.mm, z_mid]
      )
      face.edges.each { |edge| edge.hidden = true if edge.line[1].parallel?(Z_AXIS); edge.soft = true; edge.smooth = true }
      face.pushpull(-5.mm)
    end

    # ---------------- Appliquer matériau noir ----------------
    mat = Sketchup.active_model.materials["GOLA_NOIR"]
    unless mat
      mat = Sketchup.active_model.materials.add("GOLA_NOIR")
      mat.color = Sketchup::Color.new(0, 0, 0)
    end
    g_gola.material = mat
  end
end
# ======================================================
# 🔹 STYLE APPLIER
# ======================================================
class StyleApplier
  def self.apply(caisson, g, texture_path)
    famille = caisson.famille
    type    = caisson.type
    style   = caisson.style
    mat     = nil
    l, h, p = caisson.dims.values_at(:l, :h, :p)
    puts "DEBUG → Famille : #{famille} | Style : #{style}"

    # ── Si texture personnalisée différente de la valeur par défaut, appliquer à tous ──
    if texture_path != $texture_default && File.exist?(texture_path)
      mat = Sketchup.active_model.materials.add("Custom_Texture")
      mat.texture = texture_path
      if ["2H","2P","bas_evier","2PI","2P1T","2P1TI","bas_evierI","2Hhotte",
          "Armoire rangement 2P3T","Armoire rangement 2P",
          "Armoire four 2P","Armoire four+micro 2P3T",
          "Armoire four+micro 2P2T","d2H","d2HVP"].include?(type)
        mat.texture.size = [l/2, h]
      elsif ["joue_finition_bas","joue_finition_basI","joue_finition_haut",
             "joue_finition_armoire_G","joue_finition_armoire_P","djoue_finition_haut_2"].include?(type)
        mat.texture.size = [p, h]
      elsif ["d3H"].include?(type)
        mat.texture.size = [l/3, h]
      else
        mat.texture.size = [l, h]
      end
    else
      # ── Règles normales selon style/famille ──
      case style
      when :moderne
        case famille
        when "Meuble Bas","Meuble Ilot", "Meuble Haut2"
          mats = Sketchup.active_model.materials
          mat = mats["GrisFonce"] || mats.add("GrisFonce")
          mat.color = Sketchup::Color.new(51, 51, 51)

        when "Meuble Haut"
          if type.include?("Haut_ref") || type.include?("fileur_haut_ref")
            mats = Sketchup.active_model.materials
            mat = mats["GrisFonce"] || mats.add("GrisFonce")
            mat.color = Sketchup::Color.new(51, 51, 51)
          else
            mats = Sketchup.active_model.materials
            mat = mats["Marron"] || mats.add("Marron")
            texture_path_normal = $texture_default # ou le path normal
            if File.exist?(texture_path_normal)
              mat.texture = texture_path_normal
              if type.include?("2H")
                mat.texture.size = [l/2, h]
              elsif ["joue_finition_haut","joue_finition_armoire_G","joue_finition_armoire_P","djoue_finition_haut_2"].include?(type)
                mat.texture.size = [p, h]
              else
                mat.texture.size = [l, h]
              end
            else
              mat.color = Sketchup::Color.new(139, 69, 19)
            end
          end

        when "Armoire"
          mats = Sketchup.active_model.materials
          mat = mats["GrisFonce"] || mats.add("GrisFonce")
          mat.color = Sketchup::Color.new(51, 51, 51)

        else
          mat = Sketchup.active_model.materials.add("Blanc")
          mat.color = Sketchup::Color.new(51, 51, 51)
        end

      when :rustique
        mats = Sketchup.active_model.materials
        mat = mats["Rustique_Gris"] || mats.add("Rustique_Gris")
        mat.color = Sketchup::Color.new(85, 85, 85)

      else
        mats = Sketchup.active_model.materials
        mat = mats["Rustique_Gris"] || mats.add("Rustique_Gris")
        mat.color = Sketchup::Color.new(85, 85, 85)
      end
    end

    # Appliquer le matériau à tout le groupe
    apply_material_recursively(g, mat)
  end

  def self.apply_material_recursively(entity, mat)
    ents = entity.respond_to?(:entities) ? entity.entities : []

    ents.each do |ent|
      if ent.is_a?(Sketchup::Face)
        role = ent.get_attribute("CAISSON", "role")
        next if role == "vitre"  # jamais toucher les vitres
        next if role == "lumiere"
        if role == "facade" || role == "structure" || role.nil?
          ent.material = mat
          ent.back_material = mat
        end
      elsif ent.is_a?(Sketchup::Group) || ent.is_a?(Sketchup::ComponentInstance)
        role = ent.get_attribute("CAISSON", "role")
        next if role == "gola"
        next if role == "lumiere"
        apply_material_recursively(ent, mat)  # appel récursif
      end
    end
  end

  def self.colorer_caissons_selectionnes
    model = Sketchup.active_model
    sel   = model.selection

    if sel.empty?
      UI.messagebox("Sélectionne au moins un caisson")
      return
    end

    # 🎨 Choix couleur
    prompts  = ["Rouge", "Vert", "Bleu"]
    defaults = [51, 51, 51]
    input = UI.inputbox(prompts, defaults, "Choisir la couleur du caisson")

    return unless input

    r, g, b = input.map(&:to_i)

    model.start_operation("Colorer caissons", true)

    sel.each do |ent|
      next unless ent.is_a?(Sketchup::Group) || ent.is_a?(Sketchup::ComponentInstance)

      famille = ent.get_attribute("CAISSON", "famille")
      next if famille.nil?

      caisson = OpenStruct.new(
        famille: famille,
        type:    ent.get_attribute("CAISSON", "type"),
        style:   ent.get_attribute("CAISSON", "style")&.to_sym || :moderne,
        dims: {
          l: ent.get_attribute("CAISSON", "l"),
          h: ent.get_attribute("CAISSON", "h"),
          p: ent.get_attribute("CAISSON", "p")
        }
      )

      # 🔥 matériau forcé depuis la popup
      mat = model.materials.add("Caisson_Custom_#{r}_#{g}_#{b}")
      mat.color = Sketchup::Color.new(r, g, b)

      StyleApplier.apply_material_recursively(ent, mat)
    end

    model.commit_operation
  end
  # Définir la texture par défaut au démarrage
  def self.texturer_caissons
    # Boîte de dialogue pour choisir une nouvelle texture
    new_path = UI.openpanel(
      "Choisir une texture",
      "",
      "Images|*.jpg;*.jpeg;*.png||"
    )

    if new_path && File.exist?(new_path)
      $texture_path = new_path
      UI.messagebox("Texture changée avec succès : #{$texture_path}")
    else
      # Si l'utilisateur annule, on revient à la texture par défaut
      $texture_path = $texture_default
      UI.messagebox("Aucune texture sélectionnée, texture par défaut utilisée : #{$texture_path}")
    end
    CuisineBuilder.set_texture($texture_path)
  end

end






# ======================================================
# 🔹 MÉTHODE PRINCIPALE : créer le caisson
# ======================================================
def creer_caisson(famille:"Meuble bas",type: "1P", largeur: 600.mm, hauteur: 720.mm, profondeur: 560.mm,
                  style: :moderne, accessoire: :poignee, ferrage: :gauche,
                  couleur: nil, entities: Sketchup.active_model.entities)
  model = Sketchup.active_model

  model.start_operation("Créer caisson", true)

  # 1️⃣ Créer le caisson
  caisson = Caisson_cuisine.new(famille:famille,type: type, largeur: largeur, hauteur: hauteur, profondeur: profondeur,
                                style: style, accessoire: accessoire, ferrage: ferrage, couleur: couleur)

  # 2️⃣ Créer toutes les pièces (StructureBuilder)
  pieces = StructureBuilder.creer_pieces(caisson, entities)

  # 3️⃣ Assembler selon le type
  g_caisson = AssemblageBuilder.assembler(caisson, pieces, entities)

  # 4️⃣ Dessiner façades
  FacadeBuilder.dessiner(caisson, g_caisson)

  # 5️⃣ Ajouter accessoires
  AccessoireBuilder.ajouter(caisson, g_caisson)

  # 6️⃣ Appliquer style ou couleur
  StyleApplier.apply(caisson, g_caisson, $texture_path)
  model.commit_operation
  g_caisson
end


# ======================================================
# 🔹 POSITION RULES
# ======================================================
class PositionRules

  # 🔹 Variables globales de la classe
  @deplacement_x = 0.mm
  @deplacement_y = 0.mm
  class << self
    attr_accessor :deplacement_x, :deplacement_y
  end

  # 🔹 Types standard
  TYPES_STANDARD = [
    "1P", "2P", "1P1T","2P1T","3T", "bas_evier", "bas_four","lave_vaisselle",
    "porte_bouteille", "porte_pain", "2T1C", "2C","Niche_B","lave_linge",
    "joue_finition_bas","fileur_bas",
    #element ilot***--------
    "1PI", "2PI", "1P1TI","2P1TI","3TI", "bas_evierI", "bas_fourI","lave_vaisselleI",
    "porte_bouteilleI", "porte_painI", "2T1CI", "2CI","Niche_BI","lave_lingeI",
    "joue_finition_basI","fileur_basI",
    #element haut***--------
    "1H","2H","1Hhotte","2Hhotte","Hotte Classique","1HAL","2HAL","1HVG4","2HVG4",
    "1HV","2HV","1HVG","2HVG","1PR1PR","1PR1PRV","1PRAL1PRAL","1PR1PRAL","1HVG4D","2HVG4D",
    "Niche_H","joue_finition_haut","fileur_haut","Haut_ref","hotte decorative","coin_cafe",
    "fileur_haut_ref","joue_finition_ref",
    #2eme element haut***--------
    "d1HV","d2HV","d1HVG","d2HVG","d1H","d2H","d1HAL","d2HAL","d3H","d3HAL",
    "djoue_finition_haut_2","dfileur_haut_2","dNiche_H","d1HVP","d2HVP","d1HP","d2HP",
    #armoire**********-----------
    "Armoire rangement","Armoire vitree","Armoire rangement P","Armoire rangement 2P3T",
    "Armoire four+micro 2P3T","Armoire four+micro 2P2T","Armoire four",
    "Armoire four+micro","Armoire accessoire","Armoire rangement 2T",
    "Armoire four 2T","Armoire four+micro 2T","Armoire rangement 2P",
    "Armoire four 2P","Armoire four+micro 2P","colonne niche",
    "joue_finition_armoire_G", "joue_finition_armoire_P",
    "fileur_ar"
  ]

  # ======================================================
  # 🔹 REGLES DE POSE avec dx/dy dynamiques
  # ======================================================
  REGLES_POSE = {
    "angle_G" => {
      droite: {
        "angle_G" => ->(lr, pr, la, pa, rot_ref, dx, dy) { [lr, 0, rot_ref] }
      }.merge(TYPES_STANDARD.map { |t|
        [t, ->(lr, pr, la, pa, rot_ref, dx, dy) { [lr, 0, rot_ref] }]
      }.to_h),

      gauche: {
        "angle_G" => ->(lr, pr, la, pa, rot_ref, dx, dy) { [pa, -la, rot_ref + 90] }
      }.merge(TYPES_STANDARD.map { |t|
        [t, ->(lr, pr, la, pa, rot_ref, dx, dy) { [pa - dx, -la - dy, rot_ref + 90] }]
      }.to_h)
    },

    "angle_D" => {
      droite: {
        "angle_D" => ->(lr, pr, la, pa, rot_ref, dx, dy) { [lr - pa, 0, rot_ref - 90] }
      }.merge(TYPES_STANDARD.map { |t|
        [t, ->(lr, pr, la, pa, rot_ref, dx, dy) { [lr - pa + dx, -dy, rot_ref - 90] }]
      }.to_h),

      gauche: {
        "angle_D" => ->(lr, pr, la, pa, rot_ref, dx, dy) { [-la, 0, rot_ref] }
      }.merge(TYPES_STANDARD.map { |t|
        [t, ->(lr, pr, la, pa, rot_ref, dx, dy) { [-la, 0, rot_ref] }]
      }.to_h)
    },

    "standard" => {
      droite: TYPES_STANDARD.map { |t|
        [t, ->(lr, pr, la, pa, rot_ref, dx, dy) { [lr, 0, rot_ref] }]
      }.to_h.merge({
                     "angle_G" => ->(lr, pr, la, pa, rot_ref, dx, dy) { [lr + dy, pr - dx, rot_ref - 90] },
                     "angle_D" => ->(lr, pr, la, pa, rot_ref, dx, dy) { [lr, 0, rot_ref] },

                     # ✅ joue finition AR I → Y = p
                     "joue_finition_basAR_I" => ->(lr, pr, la, pa, rot_ref, dx, dy) {  [-18.mm, pr, rot_ref] }
                   }),
      gauche: TYPES_STANDARD.map { |t|
        [t, ->(lr, pr, la, pa, rot_ref, dx, dy) { [-la, 0, rot_ref] }]
      }.to_h.merge({
                     "angle_G" => ->(lr, pr, la, pa, rot_ref, dx, dy) { [-la, 0, rot_ref] },
                     "angle_D" => ->(lr, pr, la, pa, rot_ref, dx, dy) { [-dy, -la + pr - dx, rot_ref + 90] },
                     # ✅ joue finition AR I → Y = p
                     "joue_finition_basAR_I" => ->(lr, pr, la, pa, rot_ref, dx, dy) { [-18.mm, pr, rot_ref]
                     }
                   })
    }
  }
  # ─────────────── Helpers CAISSON ───────────────

  def self.attr_caisson(obj, key, defaut)
    return defaut unless obj
    obj.is_a?(Sketchup::Group) ? obj.get_attribute("CAISSON", key, defaut) : obj.send(key)
  end

  def self.largeur(obj)
    attr_caisson(obj, "largeur", 800.mm)
  end

  def self.profondeur(obj)
    attr_caisson(obj, "profondeur", 560.mm)
  end

  def self.type(obj)
    attr_caisson(obj, "type", "standard")
  end

  def self.famille(obj)
    attr_caisson(obj, "famille", "Meuble Bas")
  end


  def self.regler_deplacement(famille,type)
    # 🔥 CAS SPÉCIAUX EXACTS
    if ["d2HP_angle_D", "d2HP_angle_G","d2HP_angle_GAL","d2HP_angle_DAL"].include?(type)
      self.deplacement_x = 50.mm
      self.deplacement_y = 78.mm
      return
    end
    case famille
    when "Meuble Bas","Meuble Ilot"
      self.deplacement_x = 140.mm
      self.deplacement_y = 78.mm
    when "Meuble Haut"
      self.deplacement_x = 50.mm
      self.deplacement_y = 78.mm
    when "Meuble Haut2"
      self.deplacement_x = 150.mm
      self.deplacement_y = 78.mm
    when "Armoire"
      self.deplacement_x = 140.mm
      self.deplacement_y = 78.mm
    else
      self.deplacement_x = 0.mm
      self.deplacement_y = 0.mm
    end
  end
  # 🔹 Normalise uniquement les angles
  def self.normaliser_nom_angle(type)
    return "angle_G" if type.include?("angle") && type.include?("G")
    return "angle_D" if type.include?("angle") && type.include?("D")
    type
  end

  # 🔹 Détermine la clé de référence
  def self.determiner_type_ref(type_ref_brut)
    type = normaliser_nom_angle(type_ref_brut)
    return type if ["angle_G", "angle_D"].include?(type)
    "standard"
  end
  #decalage par rapport mur
  # position_par_famille(fam, l || lr, p || pr, normaliser_rotation(rot))
  def self.position_par_famille(famille,profondeur_caisson, l, p, rot)
    dhy = 620.mm-profondeur_caisson
    dhx =profondeur_caisson

    rules = {
      "Meuble Haut" => {
        0   => -> { [ 0,      dhy ] },
        90  => -> { [ dhx,     0 ] },
        -90 => -> { [ l - dhx,  0 ] },
        180 => -> { [ 0,  -p+620.mm+profondeur_caisson ] }
      },
      "Meuble Bas" => {
        0   => -> { [ 0,      dhy-10.mm ] },
        90  => -> { [ dhx+10.mm,     0 ] },
        -90 => -> { [ l - dhx-10.mm,  0 ] },
        180 => -> { [ 0,  -p+620.mm+profondeur_caisson+10.mm ] }
      },
      "Meuble Ilot" => {
        0   => -> { [ 0, 0 ] },
        90  => -> { [ 0, 0 ] },
        -90 => -> { [ 0, 0 ] },
        180 => -> { [ 0, 0 ] }
      },
      "Armoire" => {
        0   => -> { [ 0,      dhy ] },
        90  => -> { [ dhx,     0 ] },
        -90 => -> { [ l - dhx,  0 ] },
        180 => -> { [ 0,  -p+620.mm+profondeur_caisson ] }
      },
      "Meuble Haut2" => {
        0   => -> { [ 0,      dhy ] },
        90  => -> { [ dhx,     0 ] },
        -90 => -> { [ l - dhx,  0 ] },
        180 => -> { [ 0,  -p+620.mm+profondeur_caisson ] }
      }



    }

    rules.dig(famille, rot) || -> { [0, 0] }
  end

  #coordonnées par rapport au mur
  def self.ecraser_position!(pos, x: 0, y: 0)
    pos.x = x if x != 0
    pos.y = y if y != 0
    pos
  end

  # Bord droit cuisine – empêche le dépassement
  def self.limiter_caisson_x_droite(pos_x, largeur_caisson, largeur_piece, marge = 50.mm)
    return pos_x unless pos_x && largeur_caisson && largeur_piece

    # ✅ S'assurer que tout est en mm
    pos_x_mm           = pos_x.to_mm
    largeur_caisson_mm = largeur_caisson.to_mm
    largeur_piece_mm   = largeur_piece.to_mm
    marge_mm           = marge.to_mm

    limite_max = largeur_piece_mm - largeur_caisson_mm - marge_mm

    puts "================ LIMITER CAISSON DROITE ================"
    puts "📐 Largeur pièce        : #{largeur_piece_mm} mm"
    puts "📦 Largeur caisson      : #{largeur_caisson_mm} mm"
    puts "📏 Marge                : #{marge_mm} mm"
    puts "➡️ X actuel              : #{pos_x_mm} mm"
    puts "🧱 Limite max autorisée  : #{limite_max} mm"

    if pos_x_mm > limite_max
      puts "⚠️ Dépassement détecté"
      pos_x_mm = limite_max
    end
    puts "✅ X corrigé             : #{pos_x_mm} mm"
    puts "========================================================"

    # 🔹 Retourner en unités SketchUp
    pos_x_mm.mm
  end
  def self.limiter_caisson_x_gauche(pos_x, largeur_caisson, largeur_piece, marge = 50.mm)
    return pos_x unless pos_x && largeur_caisson && largeur_piece

    # ✅ S'assurer que tout est en mm
    pos_x_mm          = pos_x.to_mm
    largeur_caisson_mm = largeur_caisson.to_mm
    largeur_piece_mm   = largeur_piece.to_mm
    marge_mm           = marge.to_mm

    limite_max = marge_mm

    puts "================ LIMITER CAISSON DROITE ================"
    puts "📐 Largeur pièce        : #{largeur_piece_mm} mm"
    puts "📦 Largeur caisson      : #{largeur_caisson_mm} mm"
    puts "📏 Marge                : #{marge_mm} mm"
    puts "➡️ X actuel              : #{pos_x_mm} mm"
    puts "🧱 Limite max autorisée  : #{limite_max} mm"

    if pos_x_mm < limite_max
      puts "⚠️ Dépassement détecté"
      pos_x_mm = limite_max
    end
    puts "✅ X corrigé             : #{pos_x_mm} mm"
    puts "========================================================"

    # 🔹 Retourner en unités SketchUp
    pos_x_mm.mm
  end
  # 🔹 Détermine la clé de référence
  def self.determiner_type_ref(type_ref_brut)
    type = normaliser_nom_angle(type_ref_brut)
    return type if ["angle_G", "angle_D"].include?(type)
    "standard"
  end
  def self.normaliser_rotation(rot)
    r = rot % 360
    r = -90 if r == 270
    r
  end


  #coordonnées par rapport au mur
  def self.ecraser_position!(pos, x: 0, y: 0)
    pos.x = x if x != 0
    pos.y = y if y != 0
    pos
  end


  # Bord fond cuisine – limite Y négatif 90°
  def self.limiter_caisson_y_gauche90(pos_y, profondeur_piece, marge = 50.mm)
    return pos_y unless pos_y && profondeur_piece

    # 🔹 Conversion sûre en mm (NUMÉRIQUE)
    y_mm = pos_y.to_mm
    p_mm = profondeur_piece.to_mm
    m_mm = marge.to_mm

    # 🔒 LIMITE STRICTEMENT NÉGATIVE
    limite_min = -p_mm + 620.0 + m_mm
    # ex : p=3000 → -2380 + marge

    puts "================ LIMIT Y gauche90================"
    puts "p_mm        : #{p_mm}"
    puts "limite_min  : #{limite_min}"
    puts "y_avant     : #{y_mm}"

    # ❌ clamp UNIQUEMENT si dépassement
    if y_mm < limite_min
      y_mm = limite_min
    end

    puts "y_final     : #{y_mm}"
    puts "======================================================"

    # 🔹 Retour en Length SketchUp
    y_mm.mm
  end
  # Bord fond cuisine – limite Y négatif
  # ==============================================
  # Limitation Y positif – devant cuisine
  # ==============================================
  def self.limiter_caisson_y_droite90(pos_y, largeur_caisson, profondeur_piece, marge = 20.mm)
    return pos_y unless pos_y && largeur_caisson && profondeur_piece

    # 🔹 TOUT en mm (Float)
    y_mm        = pos_y.to_mm
    marge_mm    = marge.to_mm
    largeur_mm  = largeur_caisson.to_mm

    # 🔹 Limite AVANT cuisine (repère positif)
    # Référence = 620 mm
    limite_max = 620.0 - marge_mm-largeur_mm

    puts "================ LIMIT Y droite90 (MM ONLY) ================"
    puts "limite_max        : #{limite_max}"
    puts "y_avant           : #{y_mm}"
    puts "largeur_caisson   : #{largeur_mm}"

    # ❌ Clamp UNIQUEMENT si dépassement devant
    if y_mm > limite_max
      y_mm = limite_max
    end

    puts "y_final           : #{y_mm}"
    puts "============================================================"

    # 🔹 Retour en unité SketchUp
    y_mm.mm
  end

  def self.limiter_caisson_y_droite_90(pos_y, largeur_caisson, profondeur_piece, marge = 50.mm)
    return pos_y unless pos_y && largeur_caisson && profondeur_piece

    # 🔹 Tout passer en mm pour le calcul
    y_mm               = pos_y.to_mm
    largeur_caisson_mm  = largeur_caisson.to_mm
    p_mm               = profondeur_piece.to_mm
    marge_mm           = marge.to_mm

    # 🔹 Limite minimale Y : le caisson ne peut pas passer le fond
    limite_min = -p_mm + 620.0 + marge_mm

    puts "================ LIMIT Y NEGATIF (FIX) ================"
    puts "📐 Profondeur pièce  : #{p_mm} mm"
    puts "📦 Largeur caisson   : #{largeur_caisson_mm} mm"
    puts "📏 Marge             : #{marge_mm} mm"
    puts "➡️ Y avant limite     : #{y_mm} mm"
    puts "🧱 Limite minimale    : #{limite_min} mm"

    # 🔹 Appliquer la limite si dépassement
    if y_mm < limite_min+largeur_caisson_mm
      puts "⚠️ Dépassement détecté !"
      y_mm = limite_min+largeur_caisson_mm
    end

    puts "✅ Y final après limite : #{y_mm} mm"
    puts "======================================================"

    # 🔹 Retourner en unité SketchUp
    y_mm.mm
  end
  def self.limiter_caisson_y_gauche_90(pos_y, largeur_caisson, profondeur_piece, marge = 50.mm)
    return pos_y unless pos_y && largeur_caisson && profondeur_piece

    # 🔹 Tout passer en mm pour le calcul
    y_mm               = pos_y.to_mm
    largeur_caisson_mm  = largeur_caisson.to_mm
    p_mm               = profondeur_piece.to_mm
    marge_mm           = marge.to_mm

    # 🔹 Limite minimale Y : le caisson ne peut pas passer le fond
    limite_max = 620.0 - marge_mm-largeur_caisson_mm

    puts "================ LIMIT Y NEGATIF (FIX) ================"
    puts "📦 Largeur caisson   : #{largeur_caisson_mm} mm"
    puts "📏 Marge             : #{marge_mm} mm"
    puts "➡️ Y avant limite     : #{y_mm} mm"
    puts "🧱 Limite max    : #{limite_max} mm"

    # 🔹 Appliquer la limite si dépassement
    if y_mm > limite_max+largeur_caisson_mm
      y_mm = limite_max+largeur_caisson_mm
    end


    puts "✅ Y final après limite : #{y_mm} mm"
    puts "======================================================"

    # 🔹 Retourner en unité SketchUp
    y_mm.mm
  end
  # marge caisson
  def self.marge_caisson(famille, type_add_normaliser, type_angle)
    # Valeurs par famille
    case famille
    when "Meuble Haut"
      marge_angle = 50.mm
      marge_std   = 0.mm
    when "Meuble Bas","Meuble Ilot"
      marge_angle = 150.mm
      marge_std   = 0.mm
    when "Armoire"
      marge_angle = 150.mm
      marge_std   = 0.mm
    when "Meuble Haut2"
      marge_angle = 150.mm
      marge_std   = 0.mm
    else

      marge_angle = 0.mm
      marge_std   = 0.mm
    end
    type_add_normaliser == type_angle ? marge_angle : marge_std
  end

  # ─────────────── Calcul position + rotation ───────────────
  def self.calcul_position_et_rotation(caisson_ref, caisson_add,direction = :droite, altitude = 150.mm,l =nil,p=nil)

    # 🔹 Origine & transformation
    if caisson_ref
      tr_ref  = caisson_ref.transformation
      origine = Geom::Point3d.new(0,0,0).transform(tr_ref)
    else
      tr_ref  = nil
      origine = Geom::Point3d.new(0,0,0)
    end

    # 🔹 Dimensions
    lr = largeur(caisson_ref)
    pr = profondeur(caisson_ref)
    la = largeur(caisson_add)
    pa = profondeur(caisson_add)

    # 🔹 Types
    type_ref = type(caisson_ref)
    type_add = type(caisson_add)
    #pour appliquer la regle 140 ,78 et 50, 78 decalage par raaport au mur
    # 🔹 Déplacement global par famille**********************************************
    fam = famille(caisson_add)
    regler_deplacement(fam,type_add)

    # 🔹 Normalisation
    type_ref_normaliser = determiner_type_ref(type_ref)
    type_add_normaliser = normaliser_nom_angle(type_add)

    puts "*********** POSE RULE SEARCH ************"
    puts "type_ref brut : #{type_ref}"
    puts "type_ref pose : #{type_ref_normaliser}"
    puts "type_add brut : #{type_add}"
    puts "type_add pose : #{type_add_normaliser}"
    puts "direction     : #{direction}"
    regle = REGLES_POSE.dig( type_ref_normaliser, direction, type_add_normaliser)
    return :impossible unless regle

    dx, dy, rot = regle.call( lr, pr, la, pa, rotation_caisson(caisson_ref), deplacement_x, deplacement_y
    )

    puts "=== DEBUG PositionRules ==="
    puts "Famille: #{fam}"
    puts "dx: #{dx} | dy: #{dy} | rot: #{rot}"
    puts "Type ref: #{type_ref} | Type add: #{type_add}"
    puts "----------------------------"

    # 🔹 Position finale
    offset = Geom::Vector3d.new(dx, dy, 0)
    offset.transform!(tr_ref) if tr_ref
    pos = origine + offset
    pos.z = altitude

    # 🔥 ÉCRASEMENT FAMILLE / ROTATION
    rule = position_par_famille(fam,pa, l || lr, p || pr, normaliser_rotation(rot))

    x, y = rule.call
    puts "=== DEBUG ÉCRASEMENT POSITION ==="
    puts "Famille        : #{fam}"
    puts "Rotation       : #{rot}"
    puts "Dimensions (L,P): #{l || la} , #{p || pa}"
    puts "Règle retournée: x=#{x} | y=#{y}"
    puts "Position AVANT : x=#{pos.x} | y=#{pos.y}"

    ecraser_position!(pos, x: x, y: y)
    # ================= DEBUG FINAL APRÈS ÉCRASEMENT =================
    puts "========= DEBUG CAISSON APRÈS ÉCRASEMENT ========="

    # Largeur cuisine (l prioritaire sinon lr)
    largeur_cuisine = l || lr
    profondeur_cuisine = p || pr
    puts "Largeur cuisine        : #{largeur_cuisine}"

    # Largeur caisson ajouté
    puts "Largeur caisson ajouté : #{la}"

    # Famille & type caisson ajouté
    puts "Famille caisson ajouté : #{fam}"
    puts "type caisson ajouté normaliser : #{type_add_normaliser}"
    puts "Type caisson ajouté    : #{type_add}"

    # Rotation finale
    puts "Rotation finale (°)    : #{rot}"
    # Position X caisson référence
    if caisson_ref
      pos_x_ref = origine.x
      puts "Position X caisson ref : #{pos_x_ref}"
    else
      puts "Position X caisson ref : AUCUN (origine globale)"
    end
    puts "Position finale X,Y    : #{pos.x} , #{pos.y}"
    rot_n = normaliser_rotation(rot)
    #  limites et bord des caisson*********************************
    puts "========================= LIMITES CAISSON ========================="

    if ["Meuble Haut", "Meuble Bas","Armoire","Meuble Haut2","Meuble Ilot"].include?(fam)

      case rot_n

        # ==================== ROTATION 0° (X gauche / droite) ====================
      when 0
        case direction
        when :droite
          marge = marge_caisson(fam,type_add_normaliser, "angle_D")
          pos.x = limiter_caisson_x_droite(pos.x, la, largeur_cuisine, marge)

        when :gauche
          marge = marge_caisson(fam,type_add_normaliser, "angle_G")
          pos.x = limiter_caisson_x_gauche(pos.x, la, largeur_cuisine, marge)
        end

        # ==================== ROTATION +90° (Y) ====================
      when 90
        case direction
        when :gauche
          marge = marge_caisson(fam,type_add_normaliser, "angle_G")
          pos.y = limiter_caisson_y_gauche90(pos.y, profondeur_cuisine, marge)

        when :droite
          marge = marge_caisson(fam,type_add_normaliser, "angle_D")
          pos.y = limiter_caisson_y_droite90(pos.y, la, largeur_cuisine, marge)
        end

        # ==================== ROTATION -90° (Y) ====================
      when -90
        case direction
        when :gauche
          marge = marge_caisson(fam,type_add_normaliser, "angle_G")
          pos.y = limiter_caisson_y_gauche_90(pos.y, la, profondeur_cuisine, marge)

        when :droite
          marge = marge_caisson(fam,type_add_normaliser, "angle_D")
          pos.y = limiter_caisson_y_droite_90(pos.y, la, profondeur_cuisine, marge)
        end
      end
    end

    puts "Position finale X,Y après limite : #{pos.x} , #{pos.y}"



    {
      position: pos.to_a,
      rotation: rot,
      direction: direction
    }

  end


  # 🔹 Lire le type d'un caisson
  def self.type_caisson(caisson)
    if caisson.is_a?(Sketchup::Group)
      caisson.get_attribute("CAISSON", "type", "1P")
    else
      caisson.type
    end
  end

  # 🔹 Lire la rotation
  def self.rotation_caisson(caisson)
    if caisson.is_a?(Sketchup::Group)
      caisson.get_attribute("CAISSON","rotation",0)
    else
      caisson.rotation || 0
    end
  end
  def self.type_angle?(type)
    type.is_a?(String) && type.include?("angle")
  end
end


# ======================================================
# 🔹 PLACEMENT BUILDER
# ======================================================
class PlacementBuilder
  def self.positionner_et_tourner(groupe, position, rotation)
    # Translation
    tr_pos = Geom::Transformation.translation(position)

    # Rotation autour de Z (axe vertical)
    angle_rad = rotation.degrees
    tr_rot = Geom::Transformation.rotation(
      ORIGIN,
      Z_AXIS,
      angle_rad
    )

    # Appliquer rotation puis translation
    groupe.transform!(tr_rot)
    groupe.transform!(tr_pos)
  end
end

# ======================================================
# 🔹 OBSERVER POUR SURVEILLER LES SUPPRESSIONS DE CAISSONS
# ======================================================
class CaissonEntitiesObserver < Sketchup::EntitiesObserver
  def onElementRemoved(entities, entity)
    return unless entity.is_a?(Sketchup::Group)
    categorie = entity.get_attribute("CAISSON", "famille")
    return unless categorie

    if $dernier_caisson_par_categorie[categorie] == entity
      puts "⚠️ Dernier caisson supprimé pour #{categorie}, reset de la référence"
      $dernier_caisson_par_categorie[categorie] = nil
    end
  end
end
# ======================================================
# 🔹 PLACEMENT MANAGER
# ======================================================
class PlacementManager
  # 🔹 Pour mémoriser le dernier caisson par catégorie

  # 🔹 Trouver le caisson de référence (priorité : sélection > dernier > nil)
  def self.trouver_caisson_reference(categorie)
    model = Sketchup.active_model

    puts "🔹 Recherche du caisson de référence pour la catégorie : #{categorie}"

    # 1️⃣ Vérifier la sélection
    model.selection.each do |e|
      puts "DEBUG élément sélectionné : #{e} | classe: #{e.class} | valid?: #{e.valid?} | famille: #{e.get_attribute('CAISSON','famille')}"
      next unless e.is_a?(Sketchup::Group)
      next unless e.valid?
      famille_ref = e.get_attribute("CAISSON", "famille")
      familles_ok = familles_reference_autorisees(categorie)
      next unless familles_ok.include?(famille_ref)


      puts "✅ Caisson sélectionné trouvé pour #{categorie} : #{e}"
      return e
    end

    # 2️⃣ Sinon, utiliser le dernier caisson valide
    dernier = $dernier_caisson_par_categorie[categorie]
    if dernier&.valid?
      puts "✅ Aucun caisson sélectionné, dernier caisson valide utilisé : #{dernier}"
      return dernier
    end

    # 3️⃣ Aucun caisson disponible
    puts "⚠️ Aucun caisson de référence trouvé"
    nil
  end

  # 🔹 Ajout effectif dans la scène
  def self.ajouter_caisson(caisson_add, entities, pos_info)
    model = Sketchup.active_model
    model.start_operation("Ajouter caisson", true)

    g_caisson_add = creer_caisson(
      famille: caisson_add.famille,
      type: caisson_add.type,
      largeur: caisson_add.largeur,
      hauteur: caisson_add.hauteur,
      profondeur: caisson_add.profondeur,
      style: caisson_add.style,
      accessoire: caisson_add.accessoire,
      ferrage: caisson_add.ferrage,
      entities: entities
    )

    # 🔹 Positionner et tourner
    PlacementBuilder.positionner_et_tourner(
      g_caisson_add,
      pos_info[:position],
      pos_info[:rotation]
    )

    # 🔹 Définir les attributs (important pour retrouver la référence)
    g_caisson_add.set_attribute("CAISSON","type", caisson_add.type)
    g_caisson_add.set_attribute("CAISSON","famille", caisson_add.famille) # ✅ essentiel pour la sélection
    g_caisson_add.set_attribute("CAISSON","rotation", pos_info[:rotation])
    g_caisson_add.set_attribute("CAISSON","direction", pos_info[:direction])
    g_caisson_add.set_attribute("CAISSON", "largeur", caisson_add.largeur)
    g_caisson_add.set_attribute("CAISSON", "hauteur", caisson_add.hauteur)
    g_caisson_add.set_attribute("CAISSON", "profondeur", caisson_add.profondeur)
    g_caisson_add.set_attribute("CAISSON", "style", caisson_add.style.to_s)
    g_caisson_add.set_attribute("CAISSON", "accessoire", caisson_add.accessoire.to_s)
    g_caisson_add.set_attribute("CAISSON","ferrage", caisson_add.ferrage.to_s)

    model.commit_operation
    puts "✅ Caisson ajouté dans la scène : #{g_caisson_add}"
    g_caisson_add
  end

  # 🔹 Ajouter caisson depuis popup
  def self.ajouter_caisson_depuis_popup(data)
    return unless data  # annulation du popup
    if data[:largeur_cuisine].nil? || data[:profondeur_cuisine].nil?
      UI.messagebox("⚠️ Impossible d’ajouter le caisson : la pièce n’a pas été définie.")
      return
    end
    model    = Sketchup.active_model
    entities = model.entities
    categorie = data[:famille]  # "Meuble Bas", "Meuble Haut" ou "Armoire"

    # 🔹 Trouver la référence
    selection_ref = trouver_caisson_reference(categorie)

    caisson = Caisson_cuisine.new(
      famille:     data[:famille],
      type:        data[:subtype],
      largeur:     data[:largeur],
      hauteur:     data[:hauteur],
      profondeur:  data[:profondeur],
      style:       data[:style].to_sym,
      accessoire:  data[:poignee].to_sym,
      ferrage:     data[:ferrage]
    )
    puts "=== CAISSON ==="
    puts "Famille    : #{caisson.famille}"
    puts "Type       : #{caisson.type}"
    puts "Largeur    : #{caisson.largeur}"
    puts "Hauteur    : #{caisson.hauteur}"
    puts "Profondeur : #{caisson.profondeur}"
    puts "Style      : #{caisson.style}"
    puts "Accessoire : #{caisson.accessoire}"
    puts "Ferrage    : #{caisson.ferrage}"
    puts "================"

    # 🔹 Calcul de la position
    pos_info =
      if selection_ref
        puts "=== DEBUG PIÈCE ==="
        puts "Largeur pièce    : #{data[:largeur_cuisine]}"
        puts "Profondeur pièce : #{data[:profondeur_cuisine]}"
        puts "=================="
        PositionRules.calcul_position_et_rotation(
          selection_ref,
          caisson,
          data[:direction],
          data[:altitude],
          data[:largeur_cuisine],
          data[:profondeur_cuisine]
        )

      else
        puts "⚠️ Aucune référence, position par défaut"
        type_normalise = PositionRules.normaliser_nom_angle(caisson.type)
        puts "🔹 Type normalisé : #{type_normalise}"
        # Position par défaut selon la famille
        case caisson.famille
        when "Meuble Bas"
          if type_normalise == "angle_G"
            { position: [150.mm,620.mm-caisson.profondeur-10.mm, data[:altitude]], rotation: 0, direction: data[:direction] }
          elsif type_normalise == "angle_D"
            { position: [caisson.profondeur+10.mm, 620.mm-caisson.largeur-150.mm, data[:altitude]], rotation: 90, direction: data[:direction] }
          else
            { position: [0, 620.mm-caisson.profondeur-10.mm, data[:altitude]], rotation: 0, direction: data[:direction] }
          end
        when "Meuble Ilot"
          rotation_ilot = CuisineBuilder.rot_ilot
          pos =
            case rotation_ilot
            when 0
              [1550.mm, -caisson.profondeur-900.mm, data[:altitude]]
            when 90
              [data[:largeur_cuisine]-1550.mm, -900.mm-caisson.largeur, data[:altitude]]
            when -90
              [1550.mm, -900.mm, data[:altitude]]
            else
              [1520.mm+caisson.largeur,-900.mm, data[:altitude]]
            end

          { position: pos, rotation: rotation_ilot, direction: data[:direction] }

        when "Meuble Haut"
          if type_normalise == "angle_G"
            { position: [50.mm, 620.mm-caisson.profondeur, data[:altitude]], rotation: 0, direction: data[:direction] }
          elsif type_normalise == "angle_D"
            { position: [caisson.profondeur, 620.mm-caisson.largeur-50.mm, data[:altitude]], rotation: 90, direction: data[:direction] }
          else
            { position: [0, 620.mm-caisson.profondeur, data[:altitude]], rotation: 0, direction: data[:direction] }
          end

        when "Armoire"
          if type_normalise == "angle_G"
            { position: [150.mm,620.mm-caisson.profondeur, data[:altitude]], rotation: 0, direction: data[:direction] }
          elsif type_normalise == "angle_D"
            { position: [caisson.profondeur, 620.mm-caisson.largeur-150.mm, data[:altitude]], rotation: 90, direction: data[:direction] }
          else
            { position: [0, 620.mm-caisson.profondeur, data[:altitude]], rotation: 0, direction: data[:direction] }
          end
        when "Meuble Haut2"
          # Cas spéciaux pour d2HP_angle_G / d2HP_angle_D
          if caisson.type == "d2HP_angle_G"||caisson.type == "d2HP_angle_GAL"
            { position: [50.mm, 620.mm - caisson.profondeur, data[:altitude]], rotation: 0, direction: data[:direction] }
          elsif caisson.type == "d2HP_angle_D"|| caisson.type == "d2HP_angle_DAL"
            { position: [caisson.profondeur, 620.mm - caisson.largeur - 50.mm, data[:altitude]],  rotation: 90, direction: data[:direction] }
          else
            if type_normalise == "angle_G"
              { position: [150.mm,620.mm-caisson.profondeur, data[:altitude]], rotation: 0, direction: data[:direction] }
            elsif type_normalise == "angle_D"
              { position: [caisson.profondeur, 620.mm-caisson.largeur-150.mm, data[:altitude]], rotation: 90, direction: data[:direction] }
            else
              { position: [0, 620.mm-caisson.profondeur, data[:altitude]], rotation: 0, direction: data[:direction] }
            end
          end

        end
      end

    return UI.messagebox("Placement impossible") if pos_info == :impossible

    # 🔹 Ajouter le caisson
    g = ajouter_caisson(caisson, entities, pos_info)

    # 🔹 Mettre à jour la sélection et le dernier caisson pour cette catégorie
    model.selection.clear
    model.selection.add(g)
    $dernier_caisson_par_categorie[categorie] = g
    puts "✅ Dernier caisson mis à jour pour #{categorie} : #{g}"

    g
  end
  def self.familles_reference_autorisees(categorie)
    case categorie
    when "Meuble Bas"
      ["Meuble Bas", "Armoire"]
    when "Meuble Ilot"
      ["Meuble Ilot"]

    when "Meuble Haut"
      ["Meuble Haut", "Armoire"]

    when "Meuble Haut2"
      ["Meuble Haut2", "Armoire"]

    when "Armoire"
      ["Armoire", "Meuble Bas", "Meuble Haut"]

    else
      []
    end
  end

end



#*****************************************Prix totale et dimensions des pieces **************************
# *******************************************************************************************************
# Définition des accessoires par type de caisson
ACCESSOIRES_PAR_TYPE = {
  # ==============================
  # 🔹 MEUBLES BAS & ILOT
  # ==============================
  "lave_vaisselle"    => { charn: 0, pist: 0, coul: 0, pied: 0, susp: 0, poig: 0, divers: "" },
  "lave_linge"        => { charn: 0, pist: 0, coul: 0, pied: 0, susp: 0, poig: 0, divers: "" },
  "1P"                => { charn: 2, pist: 0, coul: 0, pied: 4, susp: 0, poig: 1, divers: "" },
  "2P"                => { charn: 4, pist: 0, coul: 0, pied: 4, susp: 0, poig: 2, divers: "" },
  "bas_angle_G"       => { charn: 2, pist: 0, coul: 0, pied: 4, susp: 0, poig: 1, divers: "" },
  "bas_angle_D"       => { charn: 2, pist: 0, coul: 0, pied: 4, susp: 0, poig: 1, divers: "" },
  "bas_evier"         => { charn: 4, pist: 0, coul: 0, pied: 4, susp: 0, poig: 2, divers: "tapis sous évier" },
  "bas_four"          => { charn: 0, pist: 0, coul: 0, pied: 4, susp: 0, poig: 0, divers: "" },
  "porte_bouteille"   => { charn: 0, pist: 0, coul: 0, pied: 4, susp: 0, poig: 1, divers: "Panier Bouteille" },
  "porte_pain"        => { charn: 0, pist: 0, coul: 0, pied: 4, susp: 0, poig: 1, divers: "Panier Pain" },
  "2T1C"              => { charn: 0, pist: 0, coul: 3, pied: 4, susp: 0, poig: 3, divers: "Range-couvert" },
  "3T"                => { charn: 0, pist: 0, coul: 3, pied: 4, susp: 0, poig: 3, divers: "" },
  "2C"                => { charn: 0, pist: 0, coul: 2, pied: 4, susp: 0, poig: 2, divers: "" },
  "1P1T"              => { charn: 2, pist: 0, coul: 1, pied: 4, susp: 0, poig: 2, divers: "" },
  "2P1T"              => { charn: 4, pist: 0, coul: 1, pied: 4, susp: 0, poig: 3, divers: "" },
  "Niche_B"           => { charn: 0, pist: 0, coul: 0, pied: 2, susp: 0, poig: 0, divers: "Niche B"},

  # MEUBLES ILOT (Identique Bas)
  "lave_vaisselleI"    => { charn: 0, pist: 0, coul: 0, pied: 0, susp: 0, poig: 0, divers: "" },
  "lave_lingeI"        => { charn: 0, pist: 0, coul: 0, pied: 0, susp: 0, poig: 0, divers: "" },
  "1PI"                => { charn: 2, pist: 0, coul: 0, pied: 4, susp: 0, poig: 1, divers: "" },
  "2PI"                => { charn: 4, pist: 0, coul: 0, pied: 4, susp: 0, poig: 2, divers: "" },
  "bas_angle_GI"       => { charn: 4, pist: 0, coul: 0, pied: 4, susp: 0, poig: 1, divers: "" },
  "bas_angle_DI"       => { charn: 4, pist: 0, coul: 0, pied: 4, susp: 0, poig: 1, divers: "" },
  "bas_evierI"         => { charn: 4, pist: 0, coul: 0, pied: 4, susp: 0, poig: 2, divers: "tapis sous évier" },
  "bas_fourI"          => { charn: 0, pist: 0, coul: 0, pied: 4, susp: 0, poig: 0, divers: "" },
  "porte_bouteilleI"   => { charn: 0, pist: 0, coul: 0, pied: 4, susp: 0, poig: 1, divers: "Panier Bouteille" },
  "porte_painI"        => { charn: 0, pist: 0, coul: 0, pied: 4, susp: 0, poig: 1, divers: "Panier Pain" },
  "2T1CI"              => { charn: 0, pist: 0, coul: 3, pied: 4, susp: 0, poig: 3, divers: "Range-couvert" },
  "3TI"                => { charn: 0, pist: 0, coul: 3, pied: 4, susp: 0, poig: 3, divers: "" },
  "2CI"                => { charn: 0, pist: 0, coul: 2, pied: 4, susp: 0, poig: 2, divers: "" },
  "1P1TI"              => { charn: 2, pist: 0, coul: 1, pied: 4, susp: 0, poig: 2, divers: "" },
  "2P1TI"              => { charn: 4, pist: 0, coul: 1, pied: 4, susp: 0, poig: 3, divers: "" },
  "Niche_BI"           => { charn: 0, pist: 0, coul: 0, pied: 2, susp: 0, poig: 0, divers: "Niche_B pour Ilot" },

  # ==============================
  # 🔹 MEUBLES HAUT
  # ==============================
  "1H"               => { charn: 2, pist: 0, coul: 0, pied: 0, susp: 2, poig: 1, divers: "" },
  "2H"               => { charn: 4, pist: 0, coul: 0, pied: 0, susp: 2, poig: 2, divers: "" },
  "1PR1PR"           => { charn: 4, pist: 2, coul: 0, pied: 0, susp: 2, poig: 2, divers: "" },
  "1PR1PRV"          => { charn: 4, pist: 2, coul: 0, pied: 0, susp: 2, poig: 2, divers: "Vitre" },
  "1PRAL1PRAL"       => { charn: 4, pist: 2, coul: 0, pied: 0, susp: 2, poig: 2, divers: "2 vitre et 2 profil aluminium" },
  "1PR1PRAL"         => { charn: 4, pist: 2, coul: 0, pied: 0, susp: 2, poig: 2, divers: "1 vitre et 1 profil aluminium" },
  "1HAL"             => { charn: 2, pist: 2, coul: 0, pied: 0, susp: 2, poig: 1, divers: "1 vitre et 1 profil aluminium"},
  "2HAL"             => { charn: 4, pist: 4, coul: 0, pied: 0, susp: 2, poig: 2, divers: "2 vitre et 2 profil aluminium" },
  "1HV"              => { charn: 2, pist: 0, coul: 0, pied: 0, susp: 2, poig: 1, divers: "1 Vitre" },
  "2HV"              => { charn: 4, pist: 0, coul: 0, pied: 0, susp: 2, poig: 2, divers: "2 Vitre" },
  "1HVG"             => { charn: 2, pist: 0, coul: 0, pied: 0, susp: 2, poig: 1, divers: "1 Vitre" },
  "2HVG"             => { charn: 4, pist: 0, coul: 0, pied: 0, susp: 2, poig: 2, divers: "2 Vitre" },
  "1HVG4"            => { charn: 2, pist: 0, coul: 0, pied: 0, susp: 2, poig: 1, divers: "1 Vitre"},
  "2HVG4"            => { charn: 4, pist: 0, coul: 0, pied: 0, susp: 2, poig: 2, divers: "2 Vitre" },
  "1HVG4D"           => { charn: 2, pist: 0, coul: 0, pied: 0, susp: 2, poig: 1, divers: "1 Vitre" },
  "2HVG4D"           => { charn: 4, pist: 0, coul: 0, pied: 0, susp: 2, poig: 2, divers: "2 Vitre" },
  "Haut_ref"         => { charn: 2, pist: 1, coul: 0, pied: 0, susp: 2, poig: 1, divers: "" },
  "haut_angle_G"     => { charn: 2, pist: 0, coul: 0, pied: 0, susp: 2, poig: 1, divers: "" },
  "haut_angle_D"     => { charn: 2, pist: 0, coul: 0, pied: 0, susp: 2, poig: 1, divers: "" },
  "h_angle_D1PR1PR"  => { charn: 4, pist: 2, coul: 0, pied: 0, susp: 2, poig: 2, divers: "" },
  "h_angle_G1PR1PR"  => { charn: 4, pist: 2, coul: 0, pied: 0, susp: 2, poig: 2, divers: "" },
  "h_angle_D1PR1PRV" => { charn: 4, pist: 2, coul: 0, pied: 0, susp: 2, poig: 2, divers: "1 Vitre" },
  "h_angle_G1PR1PRV" => { charn: 4, pist: 2, coul: 0, pied: 0, susp: 2, poig: 2, divers: "1 Vitre" },
  "Niche_H"          => { charn: 0, pist: 0, coul: 0, pied: 0, susp: 0, poig: 0, divers: "" },
  "1Hhotte"          => { charn: 2, pist: 0, coul: 0, pied: 0, susp: 2, poig: 1, divers: "" },
  "2Hhotte"          => { charn: 4, pist: 0, coul: 0, pied: 0, susp: 2, poig: 2, divers: "" },
  "hotte decorative" => { charn: 0, pist: 0, coul: 0, pied: 0, susp: 0, poig: 0, divers: "" },
  "Hotte Classique"  => { charn: 4, pist: 0, coul: 0, pied: 0, susp: 2, poig: 2, divers: "" },
  "coin_cafe"        => { charn: 0, pist: 0, coul: 0, pied: 0, susp: 0, poig: 0, divers: "" },

  # Finitions (Accessoires par défaut à 0)
  "joue_finition_haut" => { charn: 0, pist: 0, coul: 0, pied: 0, susp: 0, poig: 0, divers: "" },
  "fileur_haut"        => { charn: 0, pist: 0, coul: 0, pied: 0, susp: 0, poig: 0, divers: "" },
  "fileur_haut_ref"    => { charn: 0, pist: 0, coul: 0, pied: 0, susp: 0, poig: 0, divers: "" },
  "joue_finition_ref"    => { charn: 0, pist: 0, coul: 0, pied: 0, susp: 0, poig: 0, divers: "" },


  # ==============================
  # 🔹 ARMOIRES
  # ==============================

  "Armoire rangement"     => { charn: 5, pist: 0, coul: 0, pied: 4, susp: 0, poig: 2, divers: "" },
  "Armoire rangement P"   => { charn: 3, pist: 0, coul: 0, pied: 4, susp: 0, poig: 1, divers: "" },
  "Armoire rangement 2P3T"=> { charn: 6, pist: 0, coul: 3, pied: 4, susp: 0, poig: 5, divers: "" },
  "Armoire rangement 2T"  => { charn: 6, pist: 0, coul: 2, pied: 4, susp: 0, poig: 3, divers: "" },
  "Armoire rangement 2P"  => { charn: 10, pist: 0, coul: 0, pied: 4, susp: 0, poig: 4, divers: "" },
  "Armoire vitree"        => { charn: 3, pist: 0, coul: 0, pied: 4, susp: 0, poig: 0, divers: "1 Vitre" },
  "Armoire accessoire"    => { charn: 0, pist: 0, coul: 0, pied: 4, susp: 0, poig: 1, divers: "Kit 6 Paniers" },

  # Armoires Four & Micro-ondes
  "Armoire four"          => { charn: 5, pist: 0, coul: 0, pied: 4, susp: 0, poig: 2, divers: "" },
  "Armoire four 2T"       => { charn: 3, pist: 0, coul: 2, pied: 4, susp: 0, poig: 3, divers: "" },
  "Armoire four 2P"       => { charn: 10, pist: 0, coul: 0, pied: 4, susp: 0, poig: 4, divers: "" },
  "Armoire four+micro"    => { charn: 4, pist: 0, coul: 0, pied: 4, susp: 0, poig: 2, divers: "" },
  "Armoire four+micro 2T" => { charn: 2, pist: 0, coul: 2, pied: 4, susp: 0, poig: 3, divers: "" },
  "Armoire four+micro 2P" => { charn: 8, pist: 0, coul: 0, pied: 4, susp: 0, poig: 4, divers: "" },
  "Armoire four+micro 2P3T"=> { charn: 4, pist: 0, coul: 3, pied: 4, susp: 0, poig: 5, divers: "" },
  "Armoire four+micro 2P2T"=> { charn: 4, pist: 0, coul: 2, pied: 4, susp: 0, poig: 4, divers: "" },

  "colonne niche"         => { charn: 0, pist: 0, coul: 0, pied: 4, susp: 0, poig: 0, divers: "colonne niche" },

  # Armoires d'angle
  "Armoire angle_G"       => { charn: 5, pist: 0, coul: 0, pied: 4, susp: 0, poig: 1, divers: "" },
  "Armoire angle_D"       => { charn: 5, pist: 0, coul: 0, pied: 4, susp: 0, poig: 1, divers: "" },
  "Armoire angle_GB"      => { charn: 5, pist: 0, coul: 0, pied: 4, susp: 0, poig: 1, divers: "" },
  "Armoire angle_DB"      => { charn: 5, pist: 0, coul: 0, pied: 4, susp: 0, poig: 1, divers: "" },

  # Finitions (Accessoires par défaut à 0)
  "joue_finition_armoire_G" => { charn: 0, pist: 0, coul: 0, pied: 0, susp: 0, poig: 0, divers: "" },
  "joue_finition_armoire_P" => { charn: 0, pist: 0, coul: 0, pied: 0, susp: 0, poig: 0, divers: "" },
  "fileur_ar"             => { charn: 0, pist: 0, coul: 0, pied: 0, susp: 0, poig: 0, divers: "" },

  # ==============================
  # 🔹 MEUBLES HAUT_2 (P580 & P320)
  # ==============================
  # --- MEUBLES HAUT_2 (Profondeur 580mm) ---
  "d1H"            => { charn: 2, pist: 1, coul: 0, pied: 0, susp: 2, poig: 1, divers: "" },
  "d2H"            => { charn: 4, pist: 2, coul: 0, pied: 0, susp: 2, poig: 2, divers: "" },
  "d3H"            => { charn: 6, pist: 3, coul: 0, pied: 0, susp: 2, poig: 3, divers: "" },
  "d1HAL"          => { charn: 2, pist: 1, coul: 0, pied: 0, susp: 2, poig: 1, divers:  "1 vitre et 1 profil aluminium" },
  "d2HAL"          => { charn: 4, pist: 1, coul: 0, pied: 0, susp: 2, poig: 2, divers:  "1 vitre et 1 profil aluminium" },
  "d3HAL"          => { charn: 6, pist: 3, coul: 0, pied: 0, susp: 2, poig: 2, divers:  "3 vitre et 3 profil aluminium" },
  "d1HV"           => { charn: 2, pist: 1, coul: 0, pied: 0, susp: 2, poig: 1, divers: "1 Vitre" },
  "d2HV"           => { charn: 4, pist: 1, coul: 0, pied: 0, susp: 2, poig: 2, divers: "2 Vitre" },
  "dhaut_angle_G"  => { charn: 2, pist: 1, coul: 0, pied: 0, susp: 2, poig: 1, divers: "" },
  "dhaut_angle_D"  => { charn: 2, pist: 1, coul: 0, pied: 0, susp: 2, poig: 1, divers: "" },
  "dhaut_angle_GAl"=> { charn: 2, pist: 1, coul: 0, pied: 0, susp: 2, poig: 1, divers:  "1 vitre et 1 profil aluminium" },
  "dhaut_angle_DAl"=> { charn: 2, pist: 1, coul: 0, pied: 0, susp: 2, poig: 1, divers:  "1 vitre et 1 profil aluminium" },
  "dNiche_H"       => { charn: 0, pist: 1, coul: 0, pied: 0, susp: 2, poig: 0, divers: "Niche H 2 ème étage" },

  # --- MEUBLES HAUT_2 (Profondeur 320mm - P) ---
  "d1HVP"          => { charn: 2, pist: 1, coul: 0, pied: 0, susp: 2, poig: 1, divers: "1 Vitre" },
  "d2HVP"          => { charn: 4, pist: 1, coul: 0, pied: 0, susp: 2, poig: 2, divers: "2 Vitre" },
  "d1HP"           => { charn: 2, pist: 1, coul: 0, pied: 0, susp: 2, poig: 1, divers: "" },
  "d2HP"           => { charn: 2, pist: 1, coul: 0, pied: 0, susp: 2, poig: 2, divers: "" },
  "d2HP_angle_G"   => { charn: 2, pist: 1, coul: 0, pied: 0, susp: 2, poig: 1, divers: "" },
  "d2HP_angle_D"   => { charn: 2, pist: 1, coul: 0, pied: 0, susp: 2, poig: 1, divers: "" },
  "d2HP_angle_DAL" => { charn: 2, pist: 1, coul: 0, pied: 0, susp: 2, poig: 1, divers:  "1 vitre et 1 profil aluminium" },
  "d2HP_angle_GAL" => { charn: 2, pist: 1, coul: 0, pied: 0, susp: 2, poig: 1, divers:  "1 vitre et 1 profil aluminium" },

  # --- FINITIONS ---
  "djoue_finition_haut_2" => { charn: 0, pist: 0, coul: 0, pied: 0, susp: 0, poig: 0, divers: "" },
  "dfileur_haut_2"        => { charn: 0, pist: 0, coul: 0, pied: 0, susp: 0, poig: 0, divers: "" }
}

DEFAUT_ACC = { charn: 0, pist: 0, coul: 0, pied: 0, susp: 0, poig: 0, divers: "" }
DEFAUT_ACCESSOIRE = { charn: 0, pied: 4, poignee: 0, coulisse: 0, piston: 0 }
# CONSTANTES DE FILTRAGE - À PLACER EN HAUT DU FICHIER (après les autres constantes)
PIECES_STRUCTURE_A_EXCLURE = %w[
  toitn soclen joue_gn joue_dn fondn
  etagere1n etagere2n etagere3n etagere4n
].freeze

FACADES_A_EXCLURE = %w[
  porteAL porteAL1 porteAL2 porteV porteV1 porteV2 porteAPRV2
  porteAGBAL porteADBAL porteAGHAL porteADHAL
  vitre vitreG vitreD cadre_vitre cadreAL bandeau lisseau
  remplissage
].freeze
class Recapcaissons
  # =====================================================
  # 🔹 Affichage UI des caissons et export PDF
  # =====================================================
  def self.tous_les_caissons_ui(afficher_message: true, export_html: true)
    model = Sketchup.active_model
    return unless model

    caissons = model.entities.grep(Sketchup::Group).select { |g| g.get_attribute("CAISSON", "type") }
    return UI.messagebox("Aucun caisson trouvé.") if caissons.empty?

    # --- INITIALISATION ---
    total_prix = 0
    total_largeur_bas = 0.mm
    total_largeur_armoire = 0.mm
    ep18_global = {}
    ep5_global = {}
    facades_global = {}
    global_acc = { charn: 0, pist: 0, coul: 0, pied: 0, susp: 0, poig: 0 }
    total_facades = 0
    # ✅ STOCKAGE STRUCTURÉ AVEC DIMENSIONS
    liste_divers_globale = []  # Format: [{type:, largeur:, hauteur:, divers:}, ...]

    html = html_header("SOCIETE MEUBLE STYLE  - Z.I Tejra MEDENINE -")
    html += '<div class="caissons-container">'

    caissons.each_with_index do |g, idx|
      # Lecture des attributs
      famille    = g.get_attribute("CAISSON", "famille", "Meuble Bas")
      type       = g.get_attribute("CAISSON", "type", "1P")
      largeur    = g.get_attribute("CAISSON", "largeur", 800.mm)
      hauteur    = g.get_attribute("CAISSON", "hauteur", 720.mm)
      profondeur = g.get_attribute("CAISSON", "profondeur", 570.mm)
      style      = g.get_attribute("CAISSON", "style", "moderne")
      accessoire = g.get_attribute("CAISSON", "accessoire", "poignee")

      # --- CALCUL QUINCAILLERIE ---
      acc = ACCESSOIRES_PAR_TYPE[type] || DEFAUT_ACC
      nb_poig = (accessoire == "poignee") ? (acc[:poig] || 0) : 0

      global_acc[:charn] += (acc[:charn] || 0)
      global_acc[:pist]  += (acc[:pist] || 0)
      global_acc[:coul]  += (acc[:coul] || 0)
      global_acc[:pied]  += (acc[:pied] || 0)
      global_acc[:susp]  += (acc[:susp] || 0)
      global_acc[:poig]  += nb_poig

      # ✅ STOCKAGE AVEC DIMENSIONS POUR LE RÉCAPITULATIF GLOBAL
      if acc[:divers] && acc[:divers] != ""
        liste_divers_globale << {
          type: type,
          largeur: largeur.to_mm.round,
          hauteur: hauteur.to_mm.round,
          divers: acc[:divers]
        }
      end

      # Mise à jour des totaux largeur pour plinthes
      case famille
      when "Meuble Bas"  then total_largeur_bas += largeur
      when "Meuble Ilot" then total_largeur_bas += 2*largeur
      when "Armoire"     then total_largeur_armoire += largeur
      end

      prix = prix_caisson(type, style)
      total_prix += prix
      pieces = PIECES_PAR_TYPE[type] || []

      # Analyse Structure
      pieces.each do |piece_sym|
        dims = dimensions_piece_structure(famille, type, style, piece_sym, largeur, hauteur, profondeur)
        next unless dims
        dims[:nom] = piece_sym.to_s
        next if PIECES_STRUCTURE_A_EXCLURE.include?(dims[:nom])

        key = cle_piece(dims)
        if dims[:p] == 18.mm
          ep18_global[key] ? ep18_global[key][:quantite] += 1 : ep18_global[key] = dims.merge(quantite: 1)
        elsif dims[:p] == 5.mm
          ep5_global[key] ? ep5_global[key][:quantite] += 1 : ep5_global[key] = dims.merge(quantite: 1)
        end
      end

      # Analyse Facades
      pieces.each do |piece_sym|
        dims_facade = dimensions_piece_facades(famille, type, style, accessoire, piece_sym, largeur, hauteur, profondeur)
        next unless dims_facade
        dims_facade[:nom] = piece_sym.to_s
        total_facades += 1
        next if FACADES_A_EXCLURE.include?(dims_facade[:nom])
        key = cle_piece(dims_facade)
        facades_global[key] ||= dims_facade.merge(qte: 0)
        facades_global[key][:qte] += 1
      end

      # ✅ BLOC ÉQUIPEMENTS SPÉCIFIQUES PAR CAISSON (AVEC DIMENSIONS)
      liste_divers_caisson = g.get_attribute("CAISSON", "divers", [])
      liste_divers_caisson = [] unless liste_divers_caisson.is_a?(Array)

      html_divers = ""
      if liste_divers_caisson.any?
        items = liste_divers_caisson.uniq.map do |item|
          item_clean = item.to_s
                           .gsub('&', '&amp;')
                           .gsub('<', '&lt;')
                           .gsub('>', '&gt;')
                           .gsub('"', '&quot;')
          "&bull; <span style='color:#0f766e;font-weight:600'>[#{largeur.to_mm.round}×#{hauteur.to_mm.round}]</span> #{item_clean}"
        end

        html_divers = <<~HTML
        <div style="border:1px solid #3b82f6;padding:12px;background:#f0f9ff;border-radius:6px;margin-top:15px;font-size:0.95em;">
          <div style="font-weight:bold;color:#1e40af;margin-bottom:8px;display:flex;align-items:center;gap:8px;">
            <span style="background:#1e40af;color:white;padding:2px 6px;border-radius:3px;font-size:0.85em;">📏 #{largeur.to_mm.round} × #{hauteur.to_mm.round} mm</span>
            <span style="background:#dbeafe;padding:1px 6px;border-radius:3px;font-family:monospace;font-size:0.9em;">#{type}</span>
          </div>
          #{items.join('<br>')}
        </div>
      HTML
      end

      # Générer le HTML du caisson AVEC le bloc divers intégré
      html += <<~HTML
      <div class="caisson">
        #{html_caisson(idx + 1, type, largeur, hauteur, profondeur, style, prix)}
        #{html_table_pieces(famille, type, style, pieces, largeur, hauteur, profondeur)}
        #{html_table_facades(famille, type, style, accessoire, pieces, largeur, hauteur, profondeur)}
        #{html_divers}
      </div>
    HTML
    end
    html += '</div>' # Fermeture du conteneur principal

    # --- CALCULS TECHNIQUES ET PLINTHE ---
    long_plinthe = (total_largeur_bas + total_largeur_armoire).to_m
    prix_plinthe = (12.5 * long_plinthe).round(2)
    total_prix += prix_plinthe

    surf_mdf18 = 0
    ep18_global.values.each { |p| surf_mdf18 += (p[:l].to_m * p[:h].to_m * p[:quantite]) }
    surf_mdf5 = 0
    ep5_global.values.each { |p| surf_mdf5 += (p[:l].to_m * p[:h].to_m * p[:quantite]) }
    surf_facade = 0
    facades_global.values.each do |p|
      next if FACADES_A_EXCLURE.include?(p[:nom])
      surf_facade += (p[:l].to_m * p[:h].to_m * p[:qte])
    end

    # --- AFFICHAGE TABLEAUX GLOBAUX (Structure & Façades) ---
    [ [ep18_global, "18mm"], [ep5_global, "5mm"], [facades_global, "Façades"] ].each do |data, label|
      unless data.empty?
        html += "<h2>Pièces globales (#{label})</h2><table><tr><th>Nom</th><th>L</th><th>H</th><th>P</th><th>Qté</th></tr>"
        html += data.values.map { |p| "<tr><td>#{p[:nom]}</td><td>#{p[:l].to_mm.round}</td><td>#{p[:h].to_mm.round}</td><td>#{p[:p].to_mm.round}</td><td>#{p[:quantite] || p[:qte]}</td></tr>" }.join
        html += "</table>"
      end
    end

    # --- BILAN MATIÈRE ET ACCESSOIRES ---
    html += <<~HTML
    <h2 style="margin-top:30px; background:#2c3e50; color:white; padding:10px;">BILAN MATIÈRE & SURFACES</h2>
    <table>
      <tr style="background:#eee;"><th>Désignation</th><th>Valeur</th><th>Unité</th></tr>
      <tr><td>Surface MDF 18mm (Structure)</td><td>#{surf_mdf18.round(2)}</td><td>m²</td></tr>
      <tr><td>Surface MDF 5mm (Fonds)</td><td>#{surf_mdf5.round(2)}</td><td>m²</td></tr>
      <tr><td>Surface Façades (hors vitrages)</td><td>#{surf_facade.round(2)}</td><td>m²</td></tr>
      <tr style="background:#f0fdf4; font-weight:bold; color:#047857;">
      <td>Nombre total d'éléments façade/finition : tiroirs, portes (MDF, vitrées, aluminium)</td>
      <td>#{total_facades}</td>
      <td>pièces</td>
      </tr>     
      <tr><td>Longueur Plinthes</td><td>#{long_plinthe.round(2)}</td><td>ml</td></tr>
    </table>

    <h2 style="margin-top:40px; border-bottom: 2px solid #333;">RECAPITULATIF TOTAL ACCESSOIRES</h2>
    <table>
      <tr style="background:#eee;">
        <th>Charnières</th><th>Pistons</th><th>Coulisses (P)</th><th>Pieds</th><th>Suspensions</th><th>Poignées</th>
      </tr>
      <tr>
        <td>#{global_acc[:charn]}</td><td>#{global_acc[:pist]}</td><td>#{global_acc[:coul]}</td>
        <td>#{global_acc[:pied]}</td><td>#{global_acc[:susp]}</td><td>#{global_acc[:poig]}</td>
      </tr>
    </table>
    
    <h3 style="margin-top:30px;color:#1e3a8a;">ÉQUIPEMENTS SPÉCIFIQUES GLOBAUX (avec dimensions)</h3>
    <div style="border:1px solid #999;padding:15px;background:#fdfdfd;border-radius:8px;max-height:400px;overflow:auto;">
  HTML

    # ✅ AFFICHAGE GLOBAL AVEC DIMENSIONS
    if liste_divers_globale.empty?
      html += "<div style='color:#64748b;font-style:italic;padding:10px;text-align:center;'>Aucun équipement spécifique détecté</div>"
    else
      html += "<div style='line-height:1.7;'>"
      liste_divers_globale.each do |item|
        html += "<div style='padding:6px 0;border-bottom:1px dashed #e2e8f0;'>"
        html += "<span style='background:#1e40af;color:white;font-weight:bold;padding:2px 8px;border-radius:4px;font-size:0.85em;margin-right:8px;'>📏 #{item[:largeur]} × #{item[:hauteur]} mm</span>"
        html += "<span style='background:#dbeafe;padding:2px 8px;border-radius:4px;font-family:monospace;margin-right:8px;'>#{item[:type]}</span>"
        html += "<span style='color:#0f766e;font-weight:500;'>#{item[:divers]}</span>"
        html += "</div>"
      end
      html += "</div>"
    end

    html += <<~HTML
    </div>
  HTML

    html += html_footer
    UI.messagebox("💰 Prix total incluant plinthes : #{total_prix} DT") if afficher_message
    export_pdf(html) if export_html
    return total_prix
  end
  # =====================================================
  # 🔹 Calcul du prix d’un caisson selon type et style
  # =====================================================
  def self.prix_caisson(type, style)
    PRIX_CAISSON[type]&.[](style.to_sym) || 0
  end
  def self.cle_piece(p)
    "#{p[:l].to_mm.round}_#{p[:h].to_mm.round}_#{p[:p].to_mm.round}"
  end
  def self.html_header(titre)
    <<~HTML
  <!DOCTYPE html>
  <html>
  <head>
    <meta charset="utf-8">
    <style>
      body { font-family: Arial; font-size: 12px; }
       h1 { color: #333; text-align: center; }
      table { border-collapse: collapse; width: 100%; margin-bottom: 20px; }
      th, td { border: 1px solid #999; padding: 5px; text-align: center; }
      th { background: #eee; }
      .total { font-weight: bold; font-size: 14px; }

      /* Grid pour caissons */
      .caissons-container {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
        gap: 10px; /* espace entre les caissons */
      }
      .caisson {
        border: 1px solid #ccc;
        padding: 10px;
        background: #f9f9f9;
      }
/* Style bouton imprimer */
      .btn-imprimer {
        display: block;
        margin: 10px auto;
        padding: 8px 16px;
        font-size: 14px;
        background-color: #4CAF50;
        color: white;
        border: none;
        border-radius: 5px;
        cursor: pointer;
      }
      .btn-imprimer:hover {
        background-color: #45a049;
      }
    </style>
    <script>
      function imprimerPDF() {
        window.print(); // Ouvre la boîte d'impression du navigateur
      }
    </script>
  </head>
    <h1>#{titre}</h1>
    <!-- Bouton imprimer PDF -->
    <button class="btn-imprimer" onclick="imprimerPDF()">🖨️ Imprimer en PDF</button>
  HTML
  end

  def self.html_caisson(idx, type, l, h, p, style, prix)
    <<~HTML
    <h2>Caisson #{idx} – #{type}</h2>
    <p>Dimensions : #{l.to_mm.round} × #{h.to_mm.round} × #{p.to_mm.round} mm</p>
    <!--<p>Style : #{style} – Prix : #{prix} DT</p>-->
    HTML
  end

  def self.html_table_pieces(famille, type, style, pieces, l, h, p)
    rows = pieces.map do |piece|
      dim = dimensions_piece_structure(famille, type, style, piece, l, h, p)
      next unless dim
      "<tr><td>#{piece}</td><td>#{dim[:l].to_mm.round}</td><td>#{dim[:h].to_mm.round}</td><td>#{dim[:p].to_mm.round}</td></tr>"
    end.compact.join

    "<table><tr><th>Pièce</th><th>L</th><th>H</th><th>P</th></tr>#{rows}</table>"
  end
  def self.html_table_facades(famille, type, style,accessoire, pieces, l, h, p)
    rows = pieces.map do |piece|
      dim = dimensions_piece_facades(famille, type, style,accessoire, piece, l, h, p)
      next unless dim
      "<tr><td>#{piece}</td><td>#{dim[:l].to_mm.round}</td><td>#{dim[:h].to_mm.round}</td><td>#{dim[:p].to_mm.round}</td></tr>"
    end.compact.join

    "<table><tr><th>FACADE </th><th>L</th><th>H</th><th>P</th></tr>#{rows}</table>"
  end

  def self.html_footer
    "</body></html>"
  end

  # =====================================================
  # 🔹 Export PDF / HTML
  # =====================================================
  def self.export_pdf(html)
    folder = "C:\\Users\\pc\\Documents\\SketchUp\\fiche_technique"
    timestamp = Time.now.strftime("%Y%m%d_%H%M%S")
    filename = "recap_caissons_#{timestamp}.html"
    path = File.join(folder, filename)
    Dir.mkdir(folder) unless Dir.exist?(folder)
    File.write(path, html)
    system("start \"\" \"#{path}\"")
    UI.messagebox("Fichier HTML généré et ouvert : #{filename}\nImprime-le en PDF via le navigateur.")
  end



  # =====================================================
  # 🔹 Calcul dimensions pièces selon famille et type
  # =====================================================
  def self.dimensions_piece_structure(famille,type,style, piece, l, h, p)
    #structure pour tous famille
    ep=18.mm
    ep5=5.mm
    case famille
    when "Meuble Bas","Meuble Ilot"
      case piece
      when :socle_ev
        { l: l, h: 500.mm, p:ep }
      when :socle
        { l: l, h: p, p:ep }
      when :joue_g, :joue_d
        { l: h-ep, h: p, p:ep }
      when :fond
        { l: h-ep+5.mm, h: l-2*ep+10.mm, p:ep5}
      when :bande_AV,:bande_AR
        { l: l - 2*ep, h: 100.mm, p:ep}
      when :bande_B
        { l: l - 2*ep, h: 100.mm, p:ep}
      when :etagere
        { l: l - 2*ep, h: p-52.mm, p:ep}
      when :PF
        { l: 512.mm, h:h-2*ep, p:ep}
      when :bande_L
        { l: 78.mm, h:h, p:ep}

      else

        nil
      end

    when "Meuble Haut"
      case piece
      when :socle
        { l: l-2*ep, h:p, p:ep }
      when :Toit
        { l: l-2*ep, h:p, p:ep }
      when :joue_g, :joue_d
        { l: h, h: p, p:ep }
      when :fond
        { l: l-2*ep+10.mm, h: h-2*ep+10.mm, p: ep5 }
      when :PF
        { l: 352.mm, h: h-2*ep, p:ep }
      when :PF1
        { l: 352.mm, h: (h-4*ep)/2, p:ep}
      when :PF2
        { l: 352.mm, h: (h-4*ep)/2, p:ep}
      when :bande_L
        { l: 78.mm, h: l, p:ep}
      when :etagere
        { l: l - 2*ep, h: p-52.mm, p:ep}
      when :etagere1
        { l: l - 2*ep, h: p-52.mm, p:ep}
      when :etagere2
        { l: l - 2*ep, h: p-52.mm, p:ep}
      when :etagere3
        { l: l - 2*ep, h: p-52.mm, p:ep}
      when :separteur
        { l: l - 2*ep, h: p-22.mm, p:ep}
      when :bande_sep
        { l: l - 2*ep, h: 60.mm, p:ep}
        #niche haut

      else
        nil
      end
    when "Armoire"
      case piece
      when :Toit
        { l: l, h:p, p:ep }
      when :socle
        { l: l, h: p, p:ep }
      when :joue_g, :joue_d
        { l:p, h: h-2*ep, p:ep }
      when :fond_bas
        { l: l-2*ep+10.mm, h: 730.mm-2*ep, p: ep5 }
      when :fond_haut_f
        { l: l-2*ep+10.mm, h: h-1326.mm, p: ep5 }
      when :fond_haut
        { l: l-2*ep+10.mm, h: h-1724.mm, p: ep5 }
      when :fond
        { l: l-2*ep+10.mm, h: h-2*ep+10.mm, p: ep5 }
      when :etagere
        { l: l -2*ep, h: p-52.mm, p:ep}
      when :etagere1
        { l: l -2*ep, h: p-52.mm, p:ep}
      when :etagere2
        { l: l -2*ep, h: p-52.mm, p:ep}
      when :etagere3
        { l: l -2*ep, h: p-52.mm, p:ep}
      when :separteur1
        { l: l -2*ep, h: p-22.mm, p:ep}
      when :separteur2
        { l: l -2*ep, h: p-22.mm, p:ep}
      when :separteur3
        { l: l -2*ep, h: p-22.mm, p:ep}
        #colonne niche

      else

        nil
      end
    when "Meuble Haut2"
      case piece
      when :socle
        { l: l-2*ep, h:p, p:ep }
      when :Toit
        { l: l-2*ep, h:p, p:ep }
      when :joue_g, :joue_d
        { l: h, h: p, p:ep }
      when :fond
        { l: l-2*ep+10.mm, h: h-2*ep+10.mm, p: ep5 }
      when :PF
        { l: 512.mm, h:h-2*ep, p:ep}
      when :PFp
        { l: 352.mm, h: h-2*ep, p:ep }
      when :bande_L
        { l: 78.mm, h: l, p:ep}
      when :sepV1
        { l: p-22.mm, h: h-2*ep, p:ep}
      when :sepV2
        { l: p-22.mm, h: h-2*ep, p:ep}
        #niche haut_2
      else
        nil
      end
      # tu peux ajouter d'autres familles ici
    else
      nil
    end
  end

  # =====================================================
  # 🔹 Calcul dimensions pièces selon famille et type
  # =====================================================
  def self.dimensions_piece_facades(famille,type,style,accessoire, piece, l, h, p)
    ep5 = 5.mm
    ep=18.mm

    # Définir largeur par style
    largeur_style = case style.to_sym
                    when :moderne then {
                      porte: l-4.mm,
                      porte1: (l-8.mm)/2,
                      porte2: (l-8.mm)/2,
                      porte3: (l-8.mm)/2,
                      porte4: (l-8.mm)/2,
                      porte1dh: (l-12.mm)/3,
                      porte2dh: (l-12.mm)/3,
                      porte3dh: (l-12.mm)/3,
                      porteALd1: (l-12.mm)/3,
                      porteALd2: (l-12.mm)/3,
                      porteALd3: (l-12.mm)/3,
                      porteAGB: l-514.mm,
                      porteADB: l-514.mm,
                      porteAGBAL:l-514.mm,
                      porteADBAl:l-514.mm,
                      C: l-4.mm,
                      C1: l-4.mm,
                      C2: l-4.mm,
                      T: l-4.mm,
                      T1: l-4.mm,
                      T2: l-4.mm,
                      T3: l-4.mm,
                      corn1:78.mm,
                      corn2:60.mm,
                      porteAL: l-4.mm,
                      porteAL1: (l-8.mm)/2,
                      porteAL2: (l-8.mm)/2,
                      porteV: l-4.mm,
                      porteV1: (l-8.mm)/2,
                      porteV2: (l-8.mm)/2,
                      portePR1:l-4.mm,
                      portePR2:l-4.mm,
                      portePRV2:l-4.mm,
                      porteAPR1:l-354.mm,
                      porteAPR2:l-354.mm,
                      porteAPRV2:l-354.mm,
                      porteAGH:l-354.mm,
                      porteADH:l-354.mm,
                      porteAGHAL:l-354.mm,
                      porteADHAL:l-354.mm,
                      porteAGA1:l-514.mm,
                      porteAGA2:l-514.mm,
                      facade:l-4.mm,
                      joue_finition_bas:p+36.mm,
                      fileur_bas:l,
                      joue_finition_haut:p+20.mm,
                      fileur_haut:l,
                      fileur_haut_ref:l,
                      joue_finition_haut_2:p+20.mm,
                      fileur_haut_2:l,
                      joue_finition_armoire_G:p+20.mm,
                      joue_finition_armoire_P:p+20.mm,
                      fileur_armoire:l,
                      soclen:l-2*ep,
                      toitn:l-2*ep,
                      joue_gn:300.mm,
                      joue_dn:300.mm,
                      fondn:l-2*ep,
                      etagere1n:l-2*ep,
                      etagere2n:l-2*ep,
                      etagere3n:l-2*ep,
                      etagere4n:l-2*ep,
                      socle_coin_cafe:l-2*ep,
                      toit_coin_cafe:l-2*ep,
                      fond_coin_cafe:l-2*ep,
                      joue_coin_cafe_g:p,
                      joue_coin_cafe_d:p,
                      etagere_coin_cafe1:l-2*ep,
                      etagere_coin_cafe2:l-2*ep,
                      etagere_coin_cafe3:l-4*ep-2.mm,
                      etagere_coin_cafe4:l-4*ep-2.mm,
                      sepv_coin_cafe1:300.mm,
                      sepv_coin_cafe2:300.mm,
                      sepv_coin_cafe3:300.mm,
                      sepv_coin_cafe4:300.mm,
                      sepv_coin_cafe5:300.mm


                    }
                    when :rustique then {
                      porte: l-3.mm,
                      porte1: (l-6.mm)/2,
                      porte2: (l-6.mm)/2,
                      porte3: (l-6.mm)/2,
                      porte4: (l-6.mm)/2,
                      porte1dh: (l-9.mm)/3,
                      porte2dh: (l-9.mm)/3,
                      porte3dh: (l-9.mm)/3,
                      porteALd1: (l-9.mm)/3,
                      porteALd2: (l-9.mm)/3,
                      porteALd3: (l-9.mm)/3,
                      porteAGB: l-512.mm,
                      porteADB: l-512.mm,
                      porteAGBAL:l-514.mm,
                      porteADBAL:l-514.mm,
                      C: l-3.mm,
                      C1: l-3.mm,
                      C2: l-3.mm,
                      T: l-3.mm,
                      T1: l-3.mm,
                      T2: l-3.mm,
                      T3: l-3.mm,
                      corn1:78.mm,
                      corn2:60.mm,
                      porteAL: l-3.mm,
                      porteAL1: (l-6.mm)/2,
                      porteAL2: (l-6.mm)/2,
                      porteV: l-3.mm,
                      porteV1: (l-6.mm)/2,
                      porteV2: (l-6.mm)/2,
                      portePR1:l-3.mm,
                      portePR2:l-3.mm,
                      portePRV2:l-3.mm,
                      porteAPR1:l-353.mm,
                      porteAPR2:l-353.mm,
                      porteAPRV2:l-353.mm,
                      porteAGH:l-353.mm,
                      porteADH:l-353.mm,
                      porteAGHAL:l-354.mm,
                      porteADHAL:l-354.mm,
                      porteAGA1:l-512.mm,
                      porteAGA2:l-512.mm,
                      facade:l-3.mm,
                      joue_finition_bas:p+36.mm,
                      fileur_bas:l,
                      joue_finition_haut:p+20.mm,
                      joue_finition_ref:p+20.mm,
                      fileur_haut:l,
                      joue_finition_haut_2:p+20.mm,
                      fileur_haut_2:l,
                      joue_finition_armoire_G:p+20.mm,
                      joue_finition_armoire_P:p+20.mm,
                      fileur_armoire:l,
                      joue_gh:p,
                      joue_dh:p,
                      bande_deco_F:l,
                      bande_deco_C:p+60.mm-ep,
                      bande_fix1:l-2*ep,
                      bande_fix2:l-2*ep,
                      porte1:(l-3.mm)/2,
                      porte2:(l-3.mm)/2,
                      soclen:l-2*ep,
                      toitn:l-2*ep,
                      joue_gn:300.mm,
                      joue_dn:300.mm,
                      fondn:l-2*ep,
                      etagere1n:l-2*ep,
                      etagere2n:l-2*ep,
                      etagere3n:l-2*ep,
                      etagere4n:l-2*ep,
                      socle_coin_cafe:l-2*ep,
                      toit_coin_cafe:l-2*ep,
                      fond_coin_cafe:l-2*ep,
                      joue_coin_cafe_g:p,
                      joue_coin_cafe_d:p,
                      etagere_coin_cafe1:l-2*ep,
                      etagere_coin_cafe2:l-2*ep,
                      etagere_coin_cafe3:l-4*ep-2.mm,
                      etagere_coin_cafe4:l-4*ep-2.mm,
                      sepv_coin_cafe1:300.mm,
                      sepv_coin_cafe2:300.mm,
                      sepv_coin_cafe3:300.mm,
                      sepv_coin_cafe4:300.mm,
                      sepv_coin_cafe5:300.mm
                      # { joue_gh:h,joue_dh:h,bande_deco_F:50.mm,bande_deco_C:50.mm,bande_deco_C:50.mm,bande_fx1:100.mm,bande_fix2:100.mm,porte1:h-3.mm,porte2:h-3.mm]


                    }
                    else {
                      PF: 0,
                    }
                    end


    largeur = largeur_style[piece]
    return nil unless largeur   # ❗ ce n’est pas une façade
    # ===============================
    # 🔹 HAUTEUR (hash ou valeur simple)
    # ===============================
    h_calc = calcul_hauteur(famille, type, style, accessoire, h,p,ep)
    # Extraire la bonne hauteur pour la pièce
    hauteur = case h_calc when Hash
                            h_calc[piece]  # si le hash contient la pièce, on retourne sa hauteur
              else
                h_calc         # sinon c’est une valeur unique
              end

    return nil unless hauteur
    # ===============================
    # ✅ RETOUR FINAL
    # ===============================
    {
      l: largeur,
      h: hauteur,
      p: 18.mm
    }
  end
  def self.extraire_hauteur(h_calc, cle=nil)
    return h_calc unless h_calc.is_a?(Hash)
    cle ? h_calc[cle] : h_calc.values.first
  end
  # Calculer hauteur selon famille, type, style et accessoire
  def self.calcul_hauteur(famille, type, style, accessoire, h, p,ep)
    case famille
    when "Meuble Bas","Meuble Ilot"
      h_base = case accessoire.to_sym
               when :poignee then h
               when :gola    then h - 40.mm
               else h
               end

      case type.to_s
      when "1P", "porte_bouteille", "porte_pain","1PI", "porte_bouteilleI", "porte_painI"
        { porte: h_base }

      when "2P", "bas_evier","2PI", "bas_evierI"
        { porte1: h_base, porte2: h_base }

      when "bas_angle_G","bas_angle_GI"
        { porteAGB: h_base, corn1: h, corn2: h }

      when "bas_angle_D","bas_angle_DI"
        { porteADB: h_base, corn1: h, corn2: h }

      when "joue_finition_bas","joue_finition_basi"
        { joue_finition_bas: h }

      when "fileur_bas","fileur_basi"
        { fileur_bas: h }

      when "2C","2CI"
        h1 = case accessoire.to_sym
             when :poignee then style.to_sym == :rustique ? (h - 3.mm)/2 : (h - 4.mm)/2
             when :gola    then style.to_sym == :rustique ? (h - 80.mm)/2 : (h - 81.mm)/2
             else (h - 4.mm)/2
             end
        { C1: h1, C2: h1 }

      when "1P1T", "2P1T","1P1TI", "2P1TI"
        h_p = 150.mm
        h_t = case accessoire.to_sym
              when :gola    then h - h_p - 80.mm
              when :poignee then style.to_sym == :rustique ? h - 153.mm : h - 154.mm
              else h - 154.mm
              end
        type == "1P1T" || type == "1P1TI"  ? { porte: h_t, T: h_p } : { porte1: h_t, porte2: h_t, T: h_p }

      when "2T1C","2T1CI"
        if accessoire.to_sym == :poignee
          h_t = 200.mm
          h_c = h - 2*h_t - (style.to_sym == :moderne ? 8.mm : 6.mm)
        else
          h_c = style.to_sym == :moderne ? 319.5.mm : 320.mm
          h_t = (h - (style.to_sym == :moderne ? 403.5.mm : 403.mm)) / 2
        end

        { T1: h_t, T2: h_t, C: h_c }

      when "3T","3TI"
        h_t = case accessoire.to_sym
              when :poignee then style.to_sym == :rustique ? (h - 6.mm)/3 : (h - 8.mm)/3
              when :gola    then style.to_sym == :rustique ? (h - 83.mm)/3 : (h - 84.mm)/3
              else (h - 83.mm)/3
              end
        { T1: h_t, T2: h_t, T3: h_t }

      when "bas_four","bas_fourI"
        { facade: 120.mm }
      when "Niche_B","Niche_BI"
        { soclen:280.mm, toitn:280.mm,joue_gn:h, joue_dn:h,fondn:h,etagere1n:280.mm,etagere2n:280.mm }

      else
        h_base
      end

    when "Meuble Haut"
      case type.to_s
      when "1H", "1Hhotte", "Haut_ref"
        { porte: h }
      when "1HAL"
        { porteAL: h }
      when "1HV","1HVG","1HVG4","1HVG4D"
        { porteV: h }
      when "2H", "2Hhotte"
        { porte1: h, porte2: h }

      when "2HAL"
        { porteAL1: h, porteAL2: h }

      when "2HV", "2HVG","2HVG4","2HVG4D"
        { porteV1: h, porteV2: h }

      when "1PR1PR", "1PR1PRV", "h_angle_D1PR1PR", "h_angle_G1PR1PR",
        "h_angle_D1PR1PRV", "h_angle_G1PR1PRV"
        h1 = style.to_sym == :moderne ? (h - 4.mm)/2 : (h - 3.mm)/2
        type.to_s.include?("V") ? { portePR1: h1, portePRV2: h1 } : { portePR1: h1, portePR2: h1 }
      when "1PRAL1PRAL"
        h1 = style.to_sym == :moderne ? (h - 4.mm)/2 : (h - 3.mm)/2
        { porteAL: h1, porteAL: h1 }
      when "1PR1PRAL"
        h1 = style.to_sym == :moderne ? (h - 4.mm)/2 : (h - 3.mm)/2
        { portePR1: h1, porteAL: h1 }

      when "haut_angle_G"
        { porteAGH: h, corn1: h, corn2: h }

      when "haut_angle_D"
        { porteADH: h, corn1: h, corn2: h }

      when "joue_finition_haut"
        { joue_finition_haut: h }
      when "joue_finition_ref"
        { joue_finition_ref: h }

      when "fileur_haut"
        { fileur_haut: h }
      when "fileur_haut_ref"
        { fileur_haut_ref: h }
      when "Hotte Classique"
        { joue_gh:h,joue_dh:h,bande_deco_F:50.mm,bande_deco_C:50.mm,bande_deco_C:50.mm,bande_fix1:100.mm,bande_fix2:100.mm,porte1:h-3.mm,porte2:h-3.mm}

      when "Niche_H"
        { soclen:280.mm, toitn:280.mm,joue_gn:h, joue_dn:h,fondn:h,etagere1n:280.mm,etagere2n:280.mm }

      when "coin_cafe"
        { socle_coin_cafe:p-2*ep, toit_coin_cafe:p-2*ep,joue_coin_cafe_g:h, joue_coin_cafe_d:h,fond_coin_cafe:h,
          etagere_coin_cafe1:300.mm,etagere_coin_cafe2:300.mm,etagere_coin_cafe3:300.mm,etagere_coin_cafe4:300.mm,
          sepv_coin_cafe1:180.mm,sepv_coin_cafe2:180.mm,sepv_coin_cafe3:180.mm-2*ep,sepv_coin_cafe4:180.mm-2*ep,sepv_coin_cafe5:180.mm-2*ep}

      else
        {}
      end

    when "Meuble Haut2"
      h_base = case style.to_sym
               when :moderne then h - 8.mm
               when :rustique then h - 6.mm
               else h
               end
      case type.to_s
      when "d1H","d1HP"
        { porte: h_base }
      when "d2H","d2HP"
        { porte1: h_base, porte2: h_base }
      when "d3H"
        { porte1dh: h_base, porte2dh: h_base, porte3dh: h_base }
      when "d1HAL"
        { porteAL: h_base }
      when "d2HAL"
        { porteAL1: h_base, porteAL2: h_base }
      when "d3HAL"
        { porteALd1: h_base, porteALd2: h_base, porteALd3: h_base }
      when"d1HV","d1HVP"
        { porteV: h_base }
      when "d2HV","d2HVP"
        { porteV1: h_base, porteV2: h_base }
      when "dhaut_angle_G"
        { porteAGB: h_base, corn1: h, corn2: h }
      when "d2HP_angle_G"
        { porteAGH: h_base, corn1: h, corn2: h }
      when "dhaut_angle_GAl"
        { porteAGBAL: h_base, corn1: h, corn2: h }
      when "d2HP_angle_GAL"
        { porteAGHAL: h_base, corn1: h, corn2: h }
      when "dhaut_angle_D"
        { porteADB: h_base, corn1: h, corn2: h }
      when "d2HP_angle_D"
        { porteADH: h_base, corn1: h, corn2: h }
      when "dhaut_angle_DAl"
        { porteADBAL: h_base, corn1: h, corn2: h }
      when "d2HP_angle_DAL"
        { porteADHAL: h_base, corn1: h, corn2: h }
      when "djoue_finition_haut_2"
        { joue_finition_haut_2: h }
      when "dfileur_haut_2"
        { fileur_haut_2: h }
      when "dNiche_H"
        { soclen:280.mm, toitn:280.mm,joue_gn:h, joue_dn:h,fondn:h }
      else
        {}
      end

    when "Armoire"
      case type.to_s
      when "Armoire vitree"
        { porteV: h }
      when "Armoire accessoire","Armoire rangement P"
        { porte: h }
      when "Armoire rangement"
        h1, h2 = case style.to_sym
                 when :moderne
                   case accessoire.to_sym
                   when :poignee then [720.mm, h-724.mm]
                   when :gola    then [680.mm, h-720.mm]
                   else [(h-4.mm)/2, (h-4.mm)/2]
                   end
                 when :rustique
                   case accessoire.to_sym
                   when :poignee then [720.mm, h-723.mm]
                   when :gola    then [680.mm, h-720.mm]
                   else [720.mm, h-723.mm]
                   end
                 else
                   [720.mm, h-723.mm]
                 end
        { porte1: h1, porte2: h2 }
      when "Armoire angle_G","Armoire angle_D"
        h1, h2 = case style.to_sym
                 when :moderne
                   case accessoire.to_sym
                   when :poignee then [720.mm, h-724.mm]
                   when :gola    then [680.mm, h-720.mm]
                   else [(h-4.mm)/2, (h-4.mm)/2]
                   end
                 when :rustique
                   case accessoire.to_sym
                   when :poignee then [720.mm, h-723.mm]
                   when :gola    then [680.mm, h-720.mm]
                   else [720.mm, h-723.mm]
                   end
                 else
                   [720.mm, h-723.mm]
                 end
        { porteAGA1: h1, porteAGA2: h2 ,corn1:h,corn2:h}
      when "Armoire angle_GB","Armoire angle_DB"
        h1, h2 = case style.to_sym
                 when :moderne
                   case accessoire.to_sym
                   when :poignee then [720.mm, h-724.mm]
                   when :gola    then [680.mm, h-720.mm]
                   else [(h-4.mm)/2, (h-4.mm)/2]
                   end
                 when :rustique
                   case accessoire.to_sym
                   when :poignee then [720.mm, h-723.mm]
                   when :gola    then [680.mm, h-720.mm]
                   else [720.mm, h-723.mm]
                   end
                 else
                   [720.mm, h-723.mm]
                 end
        { porteAGA1: h1, porteAGA2: h2 ,corn1:720.mm,corn2:720.mm}

      when "Armoire rangement 2P"
        h_bas, h_haut = case style.to_sym
                        when :moderne
                          case accessoire.to_sym
                          when :poignee then [720.mm, h - 724.mm]
                          when :gola    then [680.mm, h - 720.mm]
                          else [(h - 4.mm)/2, (h - 4.mm)/2]
                          end
                        when :rustique
                          case accessoire.to_sym
                          when :poignee then [720.mm, h - 723.mm]
                          when :gola    then [680.mm, h - 720.mm]
                          else [720.mm, h - 723.mm]
                          end
                        else
                          [720.mm, h - 723.mm]
                        end
        { porte1: h_bas, porte2: h_bas, porte3: h_haut, porte4: h_haut }


      when "Armoire four 2P"
        h_bas, h_haut = case style.to_sym
                        when :moderne
                          case accessoire.to_sym
                          when :poignee then [720.mm, h - 1320.mm]
                          when :gola    then [680.mm, h - 1320.mm]
                          else [(h - 4.mm)/2, (h - 4.mm)/2]
                          end
                        when :rustique
                          case accessoire.to_sym
                          when :poignee then [720.mm, h - 1319.mm]
                          when :gola    then [680.mm, h - 1319.mm]
                          else [720.mm, h - 723.mm]
                          end
                        else
                          [720.mm, h - 723.mm]
                        end
        { porte1: h_bas, porte2: h_bas, porte3: h_haut, porte4: h_haut }
      when "Armoire four+micro 2P"
        h_bas, h_haut = case style.to_sym
                        when :moderne
                          case accessoire.to_sym
                          when :poignee then [720.mm, h - 1720.mm]
                          when :gola    then [680.mm, h - 1720.mm]
                          else [(h - 4.mm)/2, (h - 4.mm)/2]
                          end
                        when :rustique
                          case accessoire.to_sym
                          when :poignee then [720.mm, h - 1719.mm]
                          when :gola    then [680.mm, h - 1719.mm]
                          else [720.mm, h - 723.mm]
                          end
                        else
                          [720.mm, h - 723.mm]
                        end
        { porte1: h_bas, porte2: h_bas, porte3: h_haut, porte4: h_haut }


      when "Armoire four"
        h1, h2 = case style.to_sym
                 when :moderne
                   case accessoire.to_sym
                   when :poignee then [720.mm, h-1320.mm]
                   when :gola    then [680.mm, h-1320.mm]
                   else [(h-4.mm)/2, (h-4.mm)/2]
                   end
                 when :rustique
                   case accessoire.to_sym
                   when :poignee then [720.mm, h-1319.mm]
                   when :gola    then [680.mm, h-1319.mm]
                   else [720.mm, h-1319.mm]
                   end
                 else
                   [720.mm, h-1319.mm]
                 end
        { porte1: h1, porte2: h2 }
      when "Armoire four+micro"
        h1, h2 = case style.to_sym
                 when :moderne
                   case accessoire.to_sym
                   when :poignee then [720.mm, h-1720.mm]
                   when :gola    then [680.mm, h-1720.mm]
                   else [(h-4.mm)/2, (h-4.mm)/2]
                   end
                 when :rustique
                   case accessoire.to_sym
                   when :poignee then [720.mm, h-1719.mm]
                   when :gola    then [680.mm, h-1719.mm]
                   else [720.mm, h-1719.mm]
                   end
                 else
                   [720.mm, h-1719.mm]
                 end
        { porte1: h1, porte2: h2 }
      when "Armoire four 2T"
        h1, h2 = case style.to_sym
                 when :moderne
                   case accessoire.to_sym
                   when :poignee then [(720.mm-4.mm)/2, h-1320.mm]
                   when :gola    then [(720.mm-80.mm)/2, h-720.mm]
                   else [(h-4.mm)/2, (h-4.mm)/2]
                   end
                 when :rustique
                   case accessoire.to_sym
                   when :poignee then [(720.mm-3.mm)/2, h-1319.mm]
                   when :gola    then [(720.mm-80.mm)/2, h-1319.mm]
                   else [720.mm, h-1319.mm]
                   end
                 else
                   [720.mm, h-1319.mm]
                 end
        { porte: h2, T1: h1 ,T2:h1}
      when "Armoire four+micro 2T"
        h1, h2 = case style.to_sym
                 when :moderne
                   case accessoire.to_sym
                   when :poignee then [(720.mm-4.mm)/2, h-1720.mm]
                   when :gola    then [(720.mm-80.mm)/2, h-1720.mm]
                   else [(h-4.mm)/2, (h-4.mm)/2]
                   end
                 when :rustique
                   case accessoire.to_sym
                   when :poignee then [(720.mm-3.mm)/2, h-1719.mm]
                   when :gola    then [(720.mm-80.mm)/2, h-1719.mm]
                   else [720.mm, h-1319.mm]
                   end
                 else
                   [720.mm, h-1319.mm]
                 end
        { porte: h2, T1: h1 ,T2:h1}

      when "Armoire rangement 2T"
        h_tiroir, h_porte = case style.to_sym
                            when :moderne
                              case accessoire.to_sym
                              when :poignee then [(720.mm-4.mm)/2, h - 724.mm]
                              when :gola    then [(720.mm-80.mm)/2, h - 720.mm]
                              else [(720.mm-80.mm)/2, h - 720.mm]
                              end
                            when :rustique
                              case accessoire.to_sym
                              when :poignee then [(720.mm-3.mm)/2, h - 723.mm]
                              when :gola    then [(720.mm-80.mm)/2, h - 720.mm]
                              else [(720.mm-3.mm)/2, h - 720.mm]
                              end
                            else
                              [(720.mm-3.mm)/2, h - 720.mm]
                            end
        { T1: h_tiroir, T2: h_tiroir, porte: h_porte }

      when "Armoire rangement 2P3T"
        h_tiroir, h_porte = case style.to_sym
                            when :moderne
                              case accessoire.to_sym
                              when :poignee then [(720.mm-8.mm)/3, h - 724.mm]
                              when :gola    then [(720.mm-84.mm)/3, h - 720.mm]
                              else [(720.mm-80.mm)/2, h - 720.mm]
                              end
                            when :rustique
                              case accessoire.to_sym
                              when :poignee then [(720.mm-6.mm)/3, h - 723.mm]
                              when :gola    then [(720.mm-83.mm)/3, h - 720.mm]
                              else [(720.mm-6.mm)/3, h - 720.mm]
                              end
                            else
                              [(720.mm-6.mm)/3, h - 720.mm]
                            end
        { T1: h_tiroir, T2: h_tiroir, T3: h_tiroir, porte1: h_porte, porte2: h_porte }
      when "Armoire four+micro 2P3T"
        h_tiroir, h_porte = case style.to_sym
                            when :moderne
                              case accessoire.to_sym
                              when :poignee then [(720.mm-8.mm)/3, h-1720.mm]
                              when :gola    then [(720.mm-84.mm)/3,h-1720.mm]
                              else [(720.mm-80.mm)/2, h - 720.mm]
                              end
                            when :rustique
                              case accessoire.to_sym
                              when :poignee then [(720.mm-6.mm)/3, h-1719.mm]
                              when :gola    then [(720.mm-83.mm)/3, h-1719.mm]
                              else [(720.mm-6.mm)/3, h - 720.mm]
                              end
                            else
                              [(720.mm-6.mm)/3, h-1720.mm]
                            end
        { T1: h_tiroir, T2: h_tiroir, T3: h_tiroir, porte1: h_porte, porte2: h_porte }
      when "Armoire four+micro 2P2T"
        h_tiroir, h_porte = case style.to_sym
                            when :moderne
                              case accessoire.to_sym
                              when :poignee then [(720.mm-4.mm)/2, h-1720.mm]
                              when :gola    then [(720.mm-80.mm)/2,h-1720.mm]
                              else [(720.mm-80.mm)/2, h - 720.mm]
                              end
                            when :rustique
                              case accessoire.to_sym
                              when :poignee then [(720.mm-3.mm)/2, h-1719.mm]
                              when :gola    then [(720.mm-80.mm)/2, h-1719.mm]
                              else [(720.mm-6.mm)/3, h - 720.mm]
                              end
                            else
                              [(720.mm-3.mm)/2, h-1720.mm]
                            end
        { T1: h_tiroir, T2: h_tiroir, porte1: h_porte, porte2: h_porte }
      when "joue_finition_armoire_G"
        { joue_finition_armoire_G:h }
      when  "joue_finition_armoire_P"
        { joue_finition_armoire_P:h }
      when  "fileur_ar"
        { fileur_armoire:h}
      when "colonne niche"
        { soclen:280.mm, toitn:280.mm,joue_gn:h, joue_dn:h,fondn:h,etagere1n:280.mm,etagere2n:280.mm,etagere3n:280.mm,etagere4n:280.mm }
      else
        h - 2*ep
      end

    else
      h - 2*ep
    end
  end
end
# ----------------------------
# Observer pour afficher les dimensions d'un caisson au clic
# ----------------------------
class CaissonClickObserver < Sketchup::SelectionObserver
  def onSelectionAdded(selection, entity)
    # `entity` est l'objet ajouté, mais selection contient tous les éléments
    entity_to_show = entity
    if entity_to_show.is_a?(Sketchup::Group) && entity_to_show.get_attribute("CAISSON", "type")
      type       = entity_to_show.get_attribute("CAISSON", "type")
      famille    = entity_to_show.get_attribute("CAISSON", "famille", "Meuble Bas")
      largeur    = entity_to_show.get_attribute("CAISSON", "largeur", 800.mm)
      hauteur    = entity_to_show.get_attribute("CAISSON", "hauteur", 720.mm)
      profondeur = entity_to_show.get_attribute("CAISSON", "profondeur", 570.mm)

      # Affiche dimensions dans la barre d'état
      Sketchup.status_text = "Caisson #{type} (#{famille}) – L #{largeur.to_mm.round} × H #{hauteur.to_mm.round} × P #{profondeur.to_mm.round} mm"
    end
  end

  # Optionnel : pour mettre à jour la barre quand tu désélectionnes
  def onSelectionRemoved(selection, entity)
    Sketchup.status_text = ""
  end
end

# Attachement
Sketchup.active_model.selection.add_observer(CaissonClickObserver.new)

#***************************************** plinthe*******************************************************
# *******************************************************************************************************
# ======================================================
# 🔹 PLINTHE BUILDER – CLASSE UNIQUE
# ======================================================
# ======================================================
class PlintheBuilder
  # ---------- CONSTANTES ----------
  HAUTEUR_PLINTHE   = 150.mm
  EPAISSEUR_PLINTHE = 560.mm
  PROFONDEUR        = 570.mm
  BASE = "C:/Users/pc/Documents/SketchUp/electromenager/".freeze

  FILES = {
    lumiere:   "lumiere.skp",
    lumiere_g: "lumiere_g.skp"
  }.freeze

  TEXTURES = {
    plan_travail: "C:/Users/pc/Documents/SketchUp/texture/plan_travail.jpg"
  }.freeze
  def self.fichier(symbole)
    nom = FILES[symbole]
    return nil unless nom
    File.join(BASE, nom)
  end
  # ---------- VARIABLES DÉPENDANT DU STYLE ----------
  def self.L_EV
    style = $CUISINE_STYLE || :rustique
    case style
    when :moderne
      645.mm
    when :rustique
      645.mm
    else
      645.mm
    end
  end

  def self.P_EV
    style = $CUISINE_STYLE || :rustique
    case style
    when :moderne
      335.mm
    when :rustique
      355.mm
    else
      335.mm
    end
  end

  RECUL_Y_G =  40.mm
  RECUL_Y_D =  40.mm
  RECUL_X   =  40.mm
  Av_plan_trav=50.mm

  @@marges = {
    X:    [0.mm, 0.mm, 0.mm, 0.mm],
    Y_G:  [0.mm, 0.mm, 0.mm, 0.mm],
    Y_D:  [0.mm, 0.mm, 0.mm, 0.mm],
    X180:[0.mm, 0.mm, 0.mm, 0.mm]
  }
  # ---------- DISPATCH ----------

  def self.creer(mode)
    case mode
    when :X
      sel = Sketchup.active_model.selection
      caissons = sel.grep(Sketchup::Group).select { |g|
        ["Meuble Bas", "Armoire"].include?(g.get_attribute("CAISSON","famille"))
      }
      if caissons.empty?
        UI.messagebox("Aucun meuble bas ou armoire sélectionné")
      else
        # 🔹 Détecter les rotations présentes
        analyse_et_appliquer_regles
        rotations = caissons.map { |g| normaliser_rotation(g.get_attribute("CAISSON","rotation",0)) }.uniq
        test_selection_rot_0    if rotations.include?(0)
        test_selection_rot_90   if rotations.include?(90)
        test_selection_rot_m90  if rotations.include?(-90)
        test_selection_rot_180  if rotations.include?(180)
      end
    when :XG
      creer_X(0.mm, 0.mm, 50.mm, 50.mm)
    else
      UI.messagebox("Mode inconnu : #{mode}")
    end
  end

  # ==========================================
  # 🔹 méthode d'accès aux marges
  # ==========================================
  def self.marges
    @@marges
  end
  # 🔹 Normalise une rotation brute en 0, 90, -90 ou 180
  def self.normaliser_rotation(rot)
    rot = rot.to_i
    rot = rot % 360          # mettre entre 0 et 359
    rot -= 360 if rot > 180  # mettre entre -180 et 180
    rot = 180 if rot == -180 # uniformiser -180 → 180

    # garder uniquement les rotations valides
    case rot
    when 0, 90, -90, 180
      rot
    else
      0   # valeur par défaut si rotation invalide
    end
  end


  # ==================================================
  # 🔹 MÉTHODE GÉNÉRIQUE DE TEST PAR ROTATION
  # ==================================================
  def self.test_selection_rot(rot_voulu)
    model = Sketchup.active_model
    sel   = model.selection

    # 🔹 Sélectionner tous les meubles bas + armoires dans le modèle
    caissons = model.entities.grep(Sketchup::Group)
                    .select { |g| ["Meuble Bas", "Armoire"].include?(g.get_attribute("CAISSON","famille")) }

    return UI.messagebox("Aucun meuble bas ou armoire trouvé dans le modèle") if caissons.empty?

    # 🔹 filtrer par rotation
    caissons_rot = caissons.select { |g|
      normaliser_rotation(g.get_attribute("CAISSON","rotation", 0)) == rot_voulu
    }

    return UI.messagebox("Aucun caisson avec rotation #{rot_voulu}") if caissons_rot.empty?

    puts "=== TEST ROTATION #{rot_voulu} ==="
    puts "Nombre de caissons : #{caissons_rot.size}"

    # 🔹 désélectionner tout
    sel.clear

    # 🔹 sélectionner uniquement ceux correspondant à la rotation
    caissons_rot.each { |g| sel.add(g) }

  end


  # ==================================================
  # 🔹 MÉTHODES DE TEST SIMPLES
  # ==================================================
  def self.test_selection_rot_0
    test_selection_rot(0)
    creer_X(*self.marges[:X])

  end

  def self.test_selection_rot_90
    test_selection_rot(90)
    creer_Y_G(*self.marges[:Y_G])

  end

  def self.test_selection_rot_m90
    test_selection_rot(-90)
    creer_Y_D(*self.marges[:Y_D])
  end

  def self.test_selection_rot_180
    test_selection_rot(180)
    creer_X_180(*self.marges[:X180])
  end

  # ==================================================
  # 🔹 PLINTHE X (FAÇADE)
  # ==================================================
  def self.creer_X(marge_D_plinthe, marge_G_plinthe, marge_D_plan, marge_G_plan)

    model = Sketchup.active_model
    # ─────────────────────────────
    # Matériau PLINTHE
    # ─────────────────────────────
    mat_plinthe = model.materials["plinthe"]
    unless mat_plinthe
      mat_plinthe = model.materials.add("plinthe")
      mat_plinthe.color = Sketchup::Color.new(200, 200, 200) # gris clair
    end
    ents  = model.entities
    sel   = model.selection

    caissons = sel.grep(Sketchup::Group)
                  .select { |g| g.get_attribute("CAISSON","type") }

    return UI.messagebox("Sélectionne des caissons") if caissons.empty?

    # 🔹 Meubles bas uniquement pour le plan
    caissons_bas = caissons.select { |g|
      g.get_attribute("CAISSON","famille") == "Meuble Bas"
    }

    model.start_operation("Créer plinthe + plan (X)", true)

    # =====================================================
    # 🔹 CALCUL PLINTHE → BOUNDS
    # =====================================================
    profondeur_ref = 0
    y_vals = []
    x_min = nil
    x_max = nil

    caissons.each do |g|
      bbox = g.bounds

      x_min = bbox.min.x if x_min.nil? || bbox.min.x < x_min
      x_max = bbox.max.x if x_max.nil? || bbox.max.x > x_max

      y_vals << bbox.max.y
    end

    y_facade0 = y_vals.sum / y_vals.size
    y_facade  = y_facade0 + 10.mm   # léger recul sécurité

    # =====================================================
    # 🔹 CRÉATION PLINTHE
    # =====================================================
    g_plinthe = ents.add_group
    e = g_plinthe.entities

    p1P = Geom::Point3d.new(x_min - marge_G_plinthe, y_facade, 0)
    p2P = Geom::Point3d.new(x_max + marge_D_plinthe, y_facade, 0)
    p3P = p2P + [0, 0, HAUTEUR_PLINTHE]
    p4P = p1P + [0, 0, HAUTEUR_PLINTHE]

    face1 = e.add_face(p1P, p2P, p3P, p4P)
    face1.reverse! if face1.normal.y > 0
    face1.material = mat_plinthe
    face1.back_material = mat_plinthe
    face1.pushpull(EPAISSEUR_PLINTHE)

    g_plinthe.name = "Plinthe_continue_X"

    # =====================================================
    # 🍽️ PLAN DE TRAVAIL → MEUBLES BAS
    # =====================================================
    if caissons_bas.any?

      x_min_bas = nil
      x_max_bas = nil
      profondeur_bas = 0

      caissons_bas.each do |g|
        bbox = g.bounds

        x_min_bas = bbox.min.x if x_min_bas.nil? || bbox.min.x < x_min_bas
        x_max_bas = bbox.max.x if x_max_bas.nil? || bbox.max.x > x_max_bas

        profondeur_bas = g.get_attribute("CAISSON","profondeur", 570.mm)
      end

      g_plan_travail = ents.add_group
      e1 = g_plan_travail.entities

      p1PP = Geom::Point3d.new(x_min_bas - marge_G_plan,y_facade,870.mm)
      p2PP = Geom::Point3d.new(x_max_bas + marge_D_plan,y_facade,870.mm)
      p3PP = p2PP + [0, 0, 40.mm]
      p4PP = p1PP + [0, 0, 40.mm]

      faceP = e1.add_face(p1PP, p2PP, p3PP, p4PP)
      faceP.reverse! if faceP.normal.y > 0
      faceP.pushpull(profondeur_bas + Av_plan_trav+10.mm)
      # faux plafond ===============================================================
      hauteur_piece = $piece_data[:hauteur]
      largeur_piece =  $piece_data[:largeur]
      g_fp = ents.add_group
      e1fp =  g_fp.entities
      marges = calculer_marges_credence
      marge_G_credence = marges[:gauche]
      marge_D_credence = marges[:droite]
      x_max_limite = [x_max + marge_D_plinthe+marge_D_credence, largeur_piece].min
      x_min_limite = [x_min - marge_G_plinthe - marge_G_credence, 0].max
      p1fp = Geom::Point3d.new(x_min_limite,620.mm,hauteur_piece-150.mm)
      p2fp = Geom::Point3d.new(x_max_limite,620.mm,hauteur_piece-150.mm)
      p3fp = p2fp + [0, 0, 150.mm]
      p4fp = p1fp + [0, 0, 150.mm]

      facefp = e1fp.add_face(p1fp, p2fp, p3fp, p4fp)
      facefp.reverse! if facefp.normal.y > 0
      facefp.pushpull(750.mm)
      # lumiere ==============================================================
      x_fp_min = x_min_limite
      x_fp_max = x_max_limite
      x_centre = (x_fp_min + x_fp_max) / 2.0
      y_centre = -70.mm
      z_centre = hauteur_piece - 180.mm
      centre_fp = Geom::Point3d.new(x_centre, y_centre, z_centre)
      chemin = PlintheBuilder.fichier(:lumiere)
      return UI.messagebox("Fichier lumière manquant") unless chemin

      name = File.basename(chemin, ".skp")
      spot_def = Sketchup.active_model.definitions[name]

      unless spot_def
        UI.messagebox("❌ Composant lumière non préchargé : #{name}")
        return
      end

      # Placer le tube exactement au centre

      tr = Geom::Transformation.translation(centre_fp)
      tube = e1fp.add_instance(spot_def, tr)
      # ──────────────
      # Mise à l’échelle uniquement sur X
      # ──────────────
      bb = spot_def.bounds
      spot_x = bb.width   # largeur actuelle
      target_x = x_max_limite-x_min_limite   # largeur souhaitée
      scale_x = (target_x / spot_x.to_f)* 0.5

      tr_scale = Geom::Transformation.scaling(centre_fp, scale_x, 1, 1)
      tube.transform!(tr_scale)

      puts "✅ Spot placé et mis à l’échelle uniquement sur X"
      #=======================================================================

      # crédence ===============================================================
      g_credence = ents.add_group
      e1c =  g_credence.entities
      marges = calculer_marges_credence
      marge_G_credence = marges[:gauche]
      marge_D_credence = marges[:droite]
      p1c = Geom::Point3d.new(x_min_limite,y_facade,870.mm)
      p2c = Geom::Point3d.new(x_max_limite,y_facade,870.mm)
      p3c = p2c + [0, 0, 630.mm]
      p4c = p1c + [0, 0, 630.mm]

      facec = e1c.add_face(p1c, p2c, p3c, p4c)
      facec.reverse! if facec.normal.y > 0
      facec.pushpull(10.mm)

      # =====================================================
      # 🎨 TEXTURE PLAN DE TRAVAIL
      # =====================================================
      model = Sketchup.active_model
      mats  = model.materials

      mat_plan = mats["PLAN_TRAVAIL"]
      unless mat_plan
        mat_plan = mats.add("PLAN_TRAVAIL")

        texture_path = "C:/Users/pc/Documents/SketchUp/texture/plan_travail.jpg"
        if File.exist?(texture_path)
          mat_plan.texture = texture_path

          # 📐 échelle réelle (ex: 600x600 mm)
          mat_plan.texture.size = [600.mm, 600.mm]
        else
          mat_plan.color = Sketchup::Color.new(120, 120, 120)
          puts "⚠️ Texture plan de travail introuvable"
        end
      end
      g_plan_travail.entities.each do |ent|
        next unless ent.is_a?(Sketchup::Face)

        ent.material = mat_plan
        ent.back_material = mat_plan

      end
      g_credence.entities.each do |ent|
        next unless ent.is_a?(Sketchup::Face)

        ent.material = mat_plan
        ent.back_material = mat_plan

      end
      #=======================================================

      caisson_evier = caissons_bas.find { |g|
        g.get_attribute("CAISSON","type") == "bas_evier"
      }
      if caisson_evier

        bbox = caisson_evier.bounds

        # centre évier (aligné au caisson)
        cx = (bbox.min.x + bbox.max.x) / 2
        cy = (bbox.min.y + bbox.max.y) / 2

        # position sur le plan (dessus du plan)
        z_plan = 870.mm + 40.mm   # dessus du plan

        demi_L = PlintheBuilder.L_EV / 2
        demi_P = PlintheBuilder.P_EV / 2

        p1 = Geom::Point3d.new(cx - demi_L, cy - demi_P, z_plan)
        p2 = Geom::Point3d.new(cx + demi_L, cy - demi_P, z_plan)
        p3 = Geom::Point3d.new(cx + demi_L, cy + demi_P, z_plan)
        p4 = Geom::Point3d.new(cx - demi_L, cy + demi_P, z_plan)

        face_trou = e1.add_face(p1, p2, p3, p4)

        if face_trou
          face_trou.reverse! if face_trou.normal.z < 0
          face_trou.pushpull(-40.mm) # profondeur suffisante pour traverser le plan
        end
      end

      g_plan_travail.name = "Plan_continue_X"
    end

    model.commit_operation
  end
  # cree x180
  #==============================================================================

  # ==================================================
  # 🔹 PLINTHE X (FAÇADE)
  # ==================================================
  def self.creer_X_180(marge_D_plinthe, marge_G_plinthe, marge_D_plan, marge_G_plan)

    model = Sketchup.active_model
    mat_plinthe = model.materials["plinthe"]
    unless mat_plinthe
      mat_plinthe = model.materials.add("plinthe")
      mat_plinthe.color = Sketchup::Color.new(200, 200, 200) # gris clair
    end
    ents  = model.entities
    sel   = model.selection

    caissons = sel.grep(Sketchup::Group)
                  .select { |g| g.get_attribute("CAISSON","type") }

    return UI.messagebox("Sélectionne des caissons") if caissons.empty?

    # 🔹 Meubles bas uniquement pour le plan
    caissons_bas = caissons.select { |g|
      g.get_attribute("CAISSON","famille") == "Meuble Bas"
    }

    model.start_operation("Créer plinthe + plan (X)", true)

    # =====================================================
    # 🔹 CALCUL PLINTHE → BOUNDS
    # =====================================================
    profondeur_ref = 0
    y_vals = []
    x_min = nil
    x_max = nil

    caissons.each do |g|
      bbox = g.bounds

      x_min = bbox.min.x if x_min.nil? || bbox.min.x < x_min
      x_max = bbox.max.x if x_max.nil? || bbox.max.x > x_max

      y_vals << bbox.max.y
    end

    y_facade0 = y_vals.sum / y_vals.size
    y_facade  = y_facade0 + 10.mm   # léger recul sécurité

    # =====================================================
    # 🔹 CRÉATION PLINTHE
    # =====================================================
    g_plinthe = ents.add_group
    e = g_plinthe.entities

    p1P = Geom::Point3d.new(x_min - marge_G_plinthe, y_facade-90.mm, 0)
    p2P = Geom::Point3d.new(x_max + marge_D_plinthe, y_facade-90.mm, 0)
    p3P = p2P + [0, 0, HAUTEUR_PLINTHE]
    p4P = p1P + [0, 0, HAUTEUR_PLINTHE]

    face1 = e.add_face(p1P, p2P, p3P, p4P)
    face1.reverse! if face1.normal.y > 0
    face1.material = mat_plinthe
    face1.back_material = mat_plinthe
    face1.pushpull(EPAISSEUR_PLINTHE)

    g_plinthe.name = "Plinthe_continue_X"

    # =====================================================
    # 🍽️ PLAN DE TRAVAIL → MEUBLES BAS
    # =====================================================
    if caissons_bas.any?

      x_min_bas = nil
      x_max_bas = nil
      profondeur_bas = 0

      caissons_bas.each do |g|
        bbox = g.bounds

        x_min_bas = bbox.min.x if x_min_bas.nil? || bbox.min.x < x_min_bas
        x_max_bas = bbox.max.x if x_max_bas.nil? || bbox.max.x > x_max_bas

        profondeur_bas = g.get_attribute("CAISSON","profondeur", 570.mm)
      end

      g_plan_travail = ents.add_group
      e1 = g_plan_travail.entities

      p1PP = Geom::Point3d.new(x_min_bas - marge_G_plan,y_facade,870.mm)
      p2PP = Geom::Point3d.new(x_max_bas + marge_D_plan,y_facade,870.mm)
      p3PP = p2PP + [0, 0, 40.mm]
      p4PP = p1PP + [0, 0, 40.mm]

      faceP = e1.add_face(p1PP, p2PP, p3PP, p4PP)
      faceP.reverse! if faceP.normal.y > 0
      faceP.pushpull(profondeur_bas + Av_plan_trav+10.mm)
      #credence======================================================
      g_credence = ents.add_group
      e1c = g_credence.entities

      p1c = Geom::Point3d.new(x_min_bas - marge_G_plan,y_facade,870.mm)
      p2c = Geom::Point3d.new(x_max_bas + marge_D_plan,y_facade,870.mm)
      p3c = p2c + [0, 0, 630.mm]
      p4c = p1c + [0, 0, 630.mm]

      facec = e1c.add_face(p1c, p2c, p3c, p4c)
      facec.reverse! if facec.normal.y > 0
      facec.pushpull(10.mm)

      # =====================================================
      # 🎨 TEXTURE PLAN DE TRAVAIL
      # =====================================================
      model = Sketchup.active_model
      mats  = model.materials

      mat_plan = mats["PLAN_TRAVAIL"]
      unless mat_plan
        mat_plan = mats.add("PLAN_TRAVAIL")

        texture_path = "C:/Users/pc/Documents/SketchUp/texture/plan_travail.jpg"
        if File.exist?(texture_path)
          mat_plan.texture = texture_path

          # 📐 échelle réelle (ex: 600x600 mm)
          mat_plan.texture.size = [600.mm, 600.mm]
        else
          mat_plan.color = Sketchup::Color.new(120, 120, 120)
          puts "⚠️ Texture plan de travail introuvable"
        end
      end
      g_plan_travail.entities.each do |ent|
        next unless ent.is_a?(Sketchup::Face)

        ent.material = mat_plan
        ent.back_material = mat_plan
      end
      g_credence.entities.each do |ent|
        next unless ent.is_a?(Sketchup::Face)

        ent.material = mat_plan
        ent.back_material = mat_plan
      end
      #=======================================================

      caisson_evier = caissons_bas.find { |g|
        g.get_attribute("CAISSON","type") == "bas_evier"
      }
      if caisson_evier

        bbox = caisson_evier.bounds

        # centre évier (aligné au caisson)
        cx = (bbox.min.x + bbox.max.x) / 2
        cy = (bbox.min.y + bbox.max.y) / 2

        # position sur le plan (dessus du plan)
        z_plan = 870.mm + 40.mm   # dessus du plan

        demi_L = PlintheBuilder.L_EV / 2
        demi_P = PlintheBuilder.P_EV / 2

        p1 = Geom::Point3d.new(cx - demi_L, cy - demi_P, z_plan)
        p2 = Geom::Point3d.new(cx + demi_L, cy - demi_P, z_plan)
        p3 = Geom::Point3d.new(cx + demi_L, cy + demi_P, z_plan)
        p4 = Geom::Point3d.new(cx - demi_L, cy + demi_P, z_plan)

        face_trou = e1.add_face(p1, p2, p3, p4)

        if face_trou
          face_trou.reverse! if face_trou.normal.z < 0
          face_trou.pushpull(-40.mm) # profondeur suffisante pour traverser le plan
        end
      end

      g_plan_travail.name = "Plan_continue_X"
    end

    model.commit_operation
  end
  #===========================================================================================
  def self.creer_Y_G(marge_D_plinthe, marge_G_plinthe, marge_D_plan, marge_G_plan)

    model = Sketchup.active_model
    mat_plinthe = model.materials["plinthe"]
    unless mat_plinthe
      mat_plinthe = model.materials.add("plinthe")
      mat_plinthe.color = Sketchup::Color.new(200, 200, 200) # gris clair
    end
    ents  = model.entities
    sel   = model.selection

    caissons = sel.grep(Sketchup::Group)
                  .select { |g| g.get_attribute("CAISSON","type") }

    return UI.messagebox("Sélectionne des caissons") if caissons.empty?

    # 🔹 Meubles bas uniquement pour le plan
    caissons_bas = caissons.select { |g|
      g.get_attribute("CAISSON","famille") == "Meuble Bas"
    }

    model.start_operation("Créer plinthe + plan (Y gauche)", true)

    # =====================================================
    # 🔹 CALCUL PLINTHE → BOUNDS (CORRIGÉ)
    # =====================================================
    largeur_reelle = 0
    x_vals = []
    y_min = nil
    y_max = nil

    caissons.each do |g|
      bbox = g.bounds

      largeur_reelle += bbox.max.y - bbox.min.y

      y_min = bbox.min.y if y_min.nil? || bbox.min.y < y_min
      y_max = bbox.max.y if y_max.nil? || bbox.max.y > y_max

      x_vals << bbox.min.x
    end

    x_ref_ar0  = x_vals.sum / x_vals.size
    x_ref_ar  = x_ref_ar0-10.mm

    # =====================================================
    # 🔹 CRÉATION PLINTHE
    # =====================================================
    g_plinthe = ents.add_group
    e = g_plinthe.entities

    p1P = Geom::Point3d.new(x_ref_ar, y_max + marge_D_plinthe,0)
    p2P = Geom::Point3d.new(x_ref_ar, y_min - marge_G_plinthe,0)
    p3P = p2P + [0, 0, HAUTEUR_PLINTHE]
    p4P = p1P + [0, 0, HAUTEUR_PLINTHE]

    face1 = e.add_face(p1P, p2P, p3P, p4P)
    face1.reverse! if face1.normal.x > 0
    face1.material = mat_plinthe
    face1.back_material = mat_plinthe
    face1.pushpull(-EPAISSEUR_PLINTHE)

    g_plinthe.name = "Plinthe_continue_Y_G"

    # =====================================================
    # 🍽️ PLAN DE TRAVAIL → MEUBLES BAS (BOUNDS)
    # =====================================================
    if caissons_bas.any?

      largeur_reelle_PT = 0
      y_min_bas = nil
      y_max_bas = nil
      profondeur_bas = 0

      caissons_bas.each do |g|
        bbox = g.bounds

        largeur_reelle_PT += bbox.max.y - bbox.min.y

        y_min_bas = bbox.min.y if y_min_bas.nil? || bbox.min.y < y_min_bas
        y_max_bas = bbox.max.y if y_max_bas.nil? || bbox.max.y > y_max_bas

        profondeur_bas = g.get_attribute("CAISSON","profondeur", 570.mm)
      end

      g_plan_travail = ents.add_group
      e1 = g_plan_travail.entities
      #30.mm avancement de plan de travail par rapport porte
      y_max_limite = [y_max_bas + 600.mm + marge_D_plan, 620.mm].min
      p1PP = Geom::Point3d.new(x_ref_ar, y_max_limite,870.mm)
      p2PP = Geom::Point3d.new(x_ref_ar, y_min_bas - marge_G_plan, 870.mm)
      p3PP = p2PP + [0, 0, 40.mm]
      p4PP = p1PP + [0, 0, 40.mm]

      faceP = e1.add_face(p1PP, p2PP, p3PP, p4PP)
      faceP.reverse! if faceP.normal.y > 0
      faceP.pushpull(-profondeur_bas -Av_plan_trav-10.mm)

      # faux plafond ===============================================================
      hauteur_piece = $piece_data[:hauteur]
      g_fp = ents.add_group
      e1fp =  g_fp.entities
      y_max_limite = [y_max+600.mm + marge_D_plinthe, 620.mm].min
      p1fp = Geom::Point3d.new(0, y_max_limite,hauteur_piece-150.mm)
      p2fp = Geom::Point3d.new(0, y_min - marge_G_plinthe,hauteur_piece-150.mm)
      p3fp = p2fp + [0, 0, 150.mm]
      p4fp = p1fp + [0, 0, 150.mm]

      facefp = e1fp.add_face(p1fp, p2fp, p3fp, p4fp)
      facefp.reverse! if facefp.normal.y > 0
      facefp.pushpull(-750.mm)

      # lumiere ==============================================================
      y_fp_min = y_min - marge_G_plinthe
      y_fp_max = -80.mm
      y_centre = (y_fp_min + y_fp_max) / 2.0
      x_centre = 680.mm
      z_centre = hauteur_piece - 180.mm   # milieu du faux plafond (150 / 2)
      centre_fp = Geom::Point3d.new(x_centre, y_centre, z_centre)

      chemin = PlintheBuilder.fichier(:lumiere_g)
      return UI.messagebox("Fichier lumière introuvable") unless chemin

      defs = Sketchup.active_model.definitions
      name = File.basename(chemin, ".skp")
      spot_def = defs[name]

      unless spot_def
        UI.messagebox("❌ Composant lumière_g non préchargé : #{name}")
        return
      end

      tr = Geom::Transformation.translation(centre_fp)
      tube = e1fp.add_instance(spot_def, tr)
      # ──────────────
      # Mise à l’échelle uniquement sur Y
      # ──────────────
      bb = spot_def.bounds
      spot_y = bb.height  # ici on prend la dimension Y si besoin, ou largeur selon orientation
      target_y = (y_fp_max - y_fp_min).abs
      scale_y = (target_y / spot_y.to_f) * 0.95

      # Transformation de scale sur Y seulement
      tr_scale = Geom::Transformation.scaling(centre_fp, 1, scale_y, 1)
      tube.transform!(tr_scale)

      puts "✅ Spot placé et mis à l’échelle uniquement sur Y"
      #=======================================================================
      # credence=============================================
      g_credence = ents.add_group
      e1c = g_credence.entities
      y_max_limite = [y_max_bas + 600.mm + marge_D_plan, 620.mm].min
      #30.mm avancement de plan de travail par rapport porte
      p1c = Geom::Point3d.new(x_ref_ar, y_max_limite,870.mm)
      p2c = Geom::Point3d.new(x_ref_ar, y_min_bas - marge_G_plan, 870.mm)
      p3c = p2c + [0, 0, 630.mm]
      p4c = p1c + [0, 0, 630.mm]

      facec = e1c.add_face(p1c, p2c, p3c, p4c)
      facec.reverse! if facec.normal.y > 0
      facec.pushpull(-10.mm)

      #=======================================================

      # =====================================================
      # 🎨 TEXTURE PLAN DE TRAVAIL
      # =====================================================
      model = Sketchup.active_model
      mats  = model.materials

      mat_plan = mats["PLAN_TRAVAIL"]
      unless mat_plan
        mat_plan = mats.add("PLAN_TRAVAIL")

        texture_path = "C:/Users/pc/Documents/SketchUp/texture/plan_travail.jpg"
        if File.exist?(texture_path)
          mat_plan.texture = texture_path

          # 📐 échelle réelle (ex: 600x600 mm)
          mat_plan.texture.size = [600.mm, 600.mm]
        else
          mat_plan.color = Sketchup::Color.new(120, 120, 120)
          puts "⚠️ Texture plan de travail introuvable"
        end
      end
      g_plan_travail.entities.each do |ent|
        next unless ent.is_a?(Sketchup::Face)

        ent.material = mat_plan
        ent.back_material = mat_plan
      end
      g_credence.entities.each do |ent|
        next unless ent.is_a?(Sketchup::Face)

        ent.material = mat_plan
        ent.back_material = mat_plan
      end
      #=======================================================
      caisson_evier = caissons_bas.find { |g|
        g.get_attribute("CAISSON","type") == "bas_evier"
      }
      if caisson_evier

        bbox = caisson_evier.bounds

        # centre évier (aligné au caisson)
        cx = (bbox.min.x + bbox.max.x) / 2
        cy = (bbox.min.y + bbox.max.y) / 2

        # position sur le plan (dessus du plan)
        z_plan = 870.mm + 40.mm   # dessus du plan
        demi_L = PlintheBuilder.L_EV / 2
        demi_P = PlintheBuilder.P_EV / 2

        p1 = Geom::Point3d.new(cx - demi_P, cy - demi_L, z_plan)
        p2 = Geom::Point3d.new(cx + demi_P, cy - demi_L, z_plan)
        p3 = Geom::Point3d.new(cx + demi_P, cy + demi_L, z_plan)
        p4 = Geom::Point3d.new(cx - demi_P, cy + demi_L, z_plan)

        face_trou = e1.add_face(p1, p2, p3, p4)

        if face_trou
          face_trou.reverse! if face_trou.normal.z < 0
          face_trou.pushpull(-40.mm) # profondeur suffisante pour traverser le plan
        end
      end

      g_plan_travail.name = "Plan_continue_Y_G"
    end

    model.commit_operation
  end

  # ==================================================
  # 🔹 PLINTHE Y DROITE (CODE IDENTIQUE)
  # ==================================================
  def self.creer_Y_D(marge_D_plinthe, marge_G_plinthe, marge_D_plan, marge_G_plan)

    model = Sketchup.active_model
    mat_plinthe = model.materials["plinthe"]
    unless mat_plinthe
      mat_plinthe = model.materials.add("plinthe")
      mat_plinthe.color = Sketchup::Color.new(200, 200, 200) # gris clair
    end
    ents  = model.entities
    sel   = model.selection

    caissons = sel.grep(Sketchup::Group)
                  .select { |g| g.get_attribute("CAISSON","type") }

    return UI.messagebox("Sélectionne des caissons") if caissons.empty?

    # 🔹 Meubles bas uniquement pour le plan
    caissons_bas = caissons.select { |g|
      g.get_attribute("CAISSON","famille") == "Meuble Bas"
    }

    model.start_operation("Créer plinthe + plan (Y droite)", true)

    # =====================================================
    # 🔹 CALCUL PLINTHE → BOUNDS
    # =====================================================
    largeur_reelle = 0
    x_vals = []
    y_min = nil
    y_max = nil

    caissons.each do |g|
      bbox = g.bounds

      largeur_reelle += bbox.max.y - bbox.min.y

      y_min = bbox.min.y if y_min.nil? || bbox.min.y < y_min
      y_max = bbox.max.y if y_max.nil? || bbox.max.y > y_max

      x_vals << bbox.max.x
    end

    x_ref_ar0 = x_vals.sum / x_vals.size
    x_ref_ar  = x_ref_ar0 + 10.mm

    # =====================================================
    # 🔹 CRÉATION PLINTHE
    # =====================================================
    g_plinthe = ents.add_group
    e = g_plinthe.entities

    p1P = Geom::Point3d.new(x_ref_ar, y_min - marge_D_plinthe, 0)
    p2P = Geom::Point3d.new(x_ref_ar, y_max + marge_G_plinthe, 0)
    p3P = p2P + [0, 0, HAUTEUR_PLINTHE]
    p4P = p1P + [0, 0, HAUTEUR_PLINTHE]

    face1 = e.add_face(p1P, p2P, p3P, p4P)
    face1.reverse! if face1.normal.x < 0
    face1.material = mat_plinthe
    face1.back_material = mat_plinthe
    face1.pushpull(-EPAISSEUR_PLINTHE)

    g_plinthe.name = "Plinthe_continue_Y_D"

    # =====================================================
    # 🍽️ PLAN DE TRAVAIL → MEUBLES BAS
    # =====================================================
    if caissons_bas.any?

      largeur_reelle_PT = 0
      y_min_bas = nil
      y_max_bas = nil
      profondeur_bas = 0

      caissons_bas.each do |g|
        bbox = g.bounds

        largeur_reelle_PT += bbox.max.y - bbox.min.y

        y_min_bas = bbox.min.y if y_min_bas.nil? || bbox.min.y < y_min_bas
        y_max_bas = bbox.max.y if y_max_bas.nil? || bbox.max.y > y_max_bas

        profondeur_bas = g.get_attribute("CAISSON","profondeur", 570.mm)
      end

      g_plan_travail = ents.add_group
      e1 = g_plan_travail.entities

      p1PP = Geom::Point3d.new(x_ref_ar, y_min_bas - marge_D_plan, 870.mm)
      p2PP = Geom::Point3d.new(x_ref_ar, y_max_bas + marge_G_plan, 870.mm)
      p3PP = p2PP + [0, 0, 40.mm]
      p4PP = p1PP + [0, 0, 40.mm]

      faceP = e1.add_face(p1PP, p2PP, p3PP, p4PP)
      faceP.reverse! if faceP.normal.y < 0
      faceP.pushpull(-profondeur_bas - Av_plan_trav - 10.mm)
      # faux plafond ===============================================================
      hauteur_piece = $piece_data[:hauteur]
      largeur_piece = $piece_data[:largeur]
      g_fp = ents.add_group
      e1fp =  g_fp.entities
      y_max_limite = [ y_max +600.mm+ marge_G_plinthe, 620.mm].min
      p1fp = Geom::Point3d.new(largeur_piece, y_min - marge_D_plinthe,hauteur_piece-150.mm)
      p2fp = Geom::Point3d.new(largeur_piece,y_max_limite,hauteur_piece-150.mm)
      p3fp = p2fp + [0, 0, 150.mm]
      p4fp = p1fp + [0, 0, 150.mm]
      facefp = e1fp.add_face(p1fp, p2fp, p3fp, p4fp)
      facefp.reverse! if facefp.normal.y < 0
      facefp.pushpull(-750.mm)
      # lumiere ==============================================================
      y_fp_min = y_min - marge_D_plinthe
      y_fp_max = -80.mm
      y_centre = (y_fp_min + y_fp_max) / 2.0
      x_centre = largeur_piece-680.mm
      z_centre = hauteur_piece - 180.mm   # milieu du faux plafond (150 / 2)
      centre_fp = Geom::Point3d.new(x_centre, y_centre, z_centre)
      chemin = PlintheBuilder.fichier(:lumiere_g)
      return UI.messagebox("Fichier lumière introuvable") unless chemin

      defs = Sketchup.active_model.definitions
      name = File.basename(chemin, ".skp")
      spot_def = defs[name]

      unless spot_def
        UI.messagebox("❌ Composant lumière_g non préchargé : #{name}")
        return
      end

      tr = Geom::Transformation.translation(centre_fp)
      tube = e1fp.add_instance(spot_def, tr)
      # ──────────────
      # Mise à l’échelle uniquement sur Y
      # ──────────────
      bb = spot_def.bounds
      spot_y = bb.height  # ici on prend la dimension Y si besoin, ou largeur selon orientation
      target_y = (y_fp_max - y_fp_min).abs
      scale_y = (target_y / spot_y.to_f) * 0.95

      # Transformation de scale sur Y seulement
      tr_scale = Geom::Transformation.scaling(centre_fp, 1, scale_y, 1)
      tube.transform!(tr_scale)

      puts "✅ Spot placé et mis à l’échelle uniquement sur Y"
      #=======================================================================

      # credence ============================================
      g_credence = ents.add_group
      e1c = g_credence.entities
      y_max_limite = [y_max_bas +600.mm+ marge_G_plan, 620.mm].min
      p1c = Geom::Point3d.new(x_ref_ar, y_min_bas - marge_D_plan, 870.mm)
      p2c = Geom::Point3d.new(x_ref_ar,y_max_limite, 870.mm)
      p3c = p2c + [0, 0, 630.mm]
      p4c = p1c + [0, 0, 630.mm]

      facec = e1c.add_face(p1c, p2c, p3c, p4c)
      facec.reverse! if facec.normal.y < 0
      facec.pushpull(-10.mm)
      #======================================================
      # =====================================================
      # 🎨 TEXTURE PLAN DE TRAVAIL
      # =====================================================
      model = Sketchup.active_model
      mats  = model.materials

      mat_plan = mats["PLAN_TRAVAIL"]
      unless mat_plan
        mat_plan = mats.add("PLAN_TRAVAIL")

        texture_path = "C:/Users/pc/Documents/SketchUp/texture/plan_travail.jpg"
        if File.exist?(texture_path)
          mat_plan.texture = texture_path

          # 📐 échelle réelle (ex: 600x600 mm)
          mat_plan.texture.size = [600.mm, 600.mm]
        else
          mat_plan.color = Sketchup::Color.new(120, 120, 120)
          puts "⚠️ Texture plan de travail introuvable"
        end
      end
      g_plan_travail.entities.each do |ent|
        next unless ent.is_a?(Sketchup::Face)

        ent.material = mat_plan
        ent.back_material = mat_plan
      end
      g_credence.entities.each do |ent|
        next unless ent.is_a?(Sketchup::Face)

        ent.material = mat_plan
        ent.back_material = mat_plan
      end
      #=======================================================
      caisson_evier = caissons_bas.find { |g|
        g.get_attribute("CAISSON","type") == "bas_evier"
      }
      if caisson_evier

        bbox = caisson_evier.bounds

        # centre évier (aligné au caisson)
        cx = (bbox.min.x + bbox.max.x) / 2
        cy = (bbox.min.y + bbox.max.y) / 2

        # position sur le plan (dessus du plan)
        z_plan = 870.mm + 40.mm   # dessus du plan
        demi_L = PlintheBuilder.L_EV / 2
        demi_P = PlintheBuilder.P_EV / 2

        p1 = Geom::Point3d.new(cx - demi_P, cy - demi_L, z_plan)
        p2 = Geom::Point3d.new(cx + demi_P, cy - demi_L, z_plan)
        p3 = Geom::Point3d.new(cx + demi_P, cy + demi_L, z_plan)
        p4 = Geom::Point3d.new(cx - demi_P, cy + demi_L, z_plan)

        face_trou = e1.add_face(p1, p2, p3, p4)

        if face_trou
          face_trou.reverse! if face_trou.normal.z < 0
          face_trou.pushpull(-40.mm) # profondeur suffisante pour traverser le plan
        end
      end

      g_plan_travail.name = "Plan_continue_Y_D"
    end

    model.commit_operation
  end
  # ==========================================
  # 🔹 DÉTECTION TYPE D’ANGLE
  # ==========================================
  def self.angle_type(g)
    type = g.get_attribute("CAISSON","type","").downcase
    return :angle_d if type.include?("angle_d")
    return :angle_g if type.include?("angle_g")
    :standard
  end

  # ==========================================
  # 🔹 ANALYSE + APPLICATION DES RÈGLES
  # ==========================================
  # ==========================================
  # 🔹 ANALYSE + APPLICATION DES RÈGLES
  # ==========================================
  def self.analyse_et_appliquer_regles
    model = Sketchup.active_model
    sel   = model.selection

    caissons = sel.grep(Sketchup::Group).select { |g|
      ["Meuble Bas", "Armoire"].include?(g.get_attribute("CAISSON","famille"))
    }

    return UI.messagebox("Sélectionne des meubles bas ou armoires") if caissons.empty?

    # -----------------------------
    # GROUPER PAR ROTATION
    # -----------------------------
    groupes = caissons.group_by { |g| g.get_attribute("CAISSON","rotation", 0) }

    # -----------------------------
    # FLAGS D’ANGLE PAR ROTATION
    # -----------------------------
    rot90_angle_d   = false
    rot0_angle_d    = false
    rot0_angle_g    = false
    rotm90_angle_g  = false
    rot180_angle_d  = false
    rot180_angle_g  = false

    groupes.each do |rot, list|
      list.each do |g|
        rot_norm = normaliser_rotation(rot)
        case rot_norm
        when 90
          rot90_angle_d  = true if angle_type(g) == :angle_d
        when 0
          rot0_angle_d   = true if angle_type(g) == :angle_d
          rot0_angle_g   = true if angle_type(g) == :angle_g
        when -90
          rotm90_angle_g = true if angle_type(g) == :angle_g
        when 180
          rot180_angle_d = true if angle_type(g) == :angle_d
          rot180_angle_g = true if angle_type(g) == :angle_g
        end

        # 🔹 Affichage debug
        puts "Caisson #{g.name} → rotation brute: #{rot}, normalisée: #{rot_norm}, angle_type: #{angle_type(g)}"
      end
    end
    # -----------------------------
    # FLAGS DE PRÉSENCE DE ROTATION
    # -----------------------------
    has_rot0   = groupes.keys.any? { |r| normaliser_rotation(r) == 0 }
    has_rot90  = groupes.keys.any? { |r| normaliser_rotation(r) == 90 }
    has_rotm90 = groupes.keys.any? { |r| normaliser_rotation(r) == -90 }
    has_rot180 = groupes.keys.any? { |r| normaliser_rotation(r) == 180 }

    # -----------------------------
    # DEBUG GLOBAL (UNE SEULE FOIS)
    # -----------------------------
    puts "===================================="
    puts "🔍 ANALYSE CUISINE"
    puts "rot0_angle_d   = #{rot0_angle_d}"
    puts "rot0_angle_g   = #{rot0_angle_g}"
    puts "rot90_angle_d  = #{rot90_angle_d}"
    puts "rotm90_angle_g = #{rotm90_angle_g}"
    puts "rot180_angle_d = #{rot180_angle_d}"
    puts "rot180_angle_g = #{rot180_angle_g}"
    puts "------------------------------------"
    puts "has_rot0   = #{has_rot0}"
    puts "has_rot90  = #{has_rot90}"
    puts "has_rotm90 = #{has_rotm90}"
    puts "has_rot180 = #{has_rot180}"
    puts "===================================="
    # ---- CAS 1 ----
    if rot90_angle_d && !rot0_angle_d && !rot0_angle_g && !rotm90_angle_g
      puts "✅ CAS 1 détecté"
      @@marges[:X]   = [0.mm, 158.mm, 0.mm, 28.mm]
      @@marges[:Y_G] = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_D] = [0.mm, 0.mm, 0.mm, 0.mm]

      # ---- CAS 2 ----
    elsif rot90_angle_d && !rot0_angle_d && !rot0_angle_g && rotm90_angle_g
      puts "✅ CAS 2 détecté"
      @@marges[:X]   = [158.mm, 158.mm, 28.mm, 28.mm]
      @@marges[:Y_G] = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_D] = [0.mm, 0.mm, 0.mm, 0.mm]

      # ---- CAS 3 ----
    elsif rot90_angle_d && rot0_angle_d && !rotm90_angle_g
      puts "✅ CAS 3 détecté"
      @@marges[:X]   = [0.mm, 158.mm, 0.mm, 28.mm]
      @@marges[:Y_G] = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_D] = [0.mm, 158.mm, 0.mm, 28.mm]

      # ---- CAS 4 ----
    elsif !rot90_angle_d && !rot0_angle_d && !rot0_angle_g && !rotm90_angle_g
      puts "✅ CAS 4 détecté"
      @@marges[:X]   = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_G] = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_D] = [0.mm, 0.mm, 0.mm, 0.mm]

      # ---- CAS 5 ----
    elsif !rot90_angle_d && !rot0_angle_d && !rot0_angle_g && rotm90_angle_g
      puts "✅ CAS 5 détecté"
      @@marges[:X]   = [158.mm, 0.mm, 28.mm, 0.mm]
      @@marges[:Y_G] = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_D] = [0.mm, 0.mm, 0.mm, 0.mm]

      # ---- CAS 6 ----
    elsif !rot90_angle_d && rot0_angle_d && !rotm90_angle_g
      puts "✅ CAS 6 détecté"
      @@marges[:X]   = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_G] = [158.mm, 0.mm, 28.mm, 0.mm]
      @@marges[:Y_D] = [0.mm, 158.mm, 0.mm, 28.mm]

      # ---- CAS 7 ----
    elsif !rot90_angle_d && rot0_angle_d && rotm90_angle_g
      puts "✅ CAS 7 détecté"
      @@marges[:X]   = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_G] = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_D] = [0.mm, 158.mm, 0.mm, 28.mm]

      # ---- CAS 8 ----
    elsif !rot90_angle_d && rot0_angle_d && rot0_angle_g && !rotm90_angle_g
      puts "✅ CAS 8 détecté"
      @@marges[:X]   = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_D] = [0.mm, 158.mm, 0.mm, 28.mm]
      @@marges[:Y_G] = [158.mm, 0.mm, 28.mm, 0.mm]

      # ---- CAS 9 ----
    elsif !rot90_angle_d && rot0_angle_g && !rotm90_angle_g
      puts "✅ CAS 9 détecté"
      @@marges[:X]   = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_G] = [158.mm, 0.mm, 28.mm, 0.mm]
      @@marges[:Y_D] = [0.mm, 0.mm, 0.mm, 0.mm]

      # ---- CAS 10 ----
    elsif !rot90_angle_d && rot0_angle_g && !rotm90_angle_g
      puts "✅ CAS 10 détecté"
      @@marges[:X]   = [158.mm, 0.mm, 28.mm, 0.mm]
      @@marges[:Y_G] = [158.mm, 0.mm, 28.mm, 0.mm]
      @@marges[:Y_D] = [0.mm, 0.mm, 0.mm, 0.mm]

      # ---- CAS 11 ----
    elsif !rot90_angle_d && !rot0_angle_d && !rot0_angle_g && !rotm90_angle_g && (rot180_angle_d || rot180_angle_g)
      puts "✅ CAS 10 détecté"
      @@marges[:X180]   = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_G]    = rot180_angle_g ? [158.mm, 0.mm, 28.mm, 0.mm] : [0.mm, 0.mm, 0.mm, 0.mm]
      # ---- CAS 12 : Cuisine en U – angles gauches ----

    elsif !rot0_angle_d && rot0_angle_g && !rot90_angle_d && rotm90_angle_g && !rot180_angle_d && !rot180_angle_g
      puts "✅ CAS 12 détecté"
      @@marges[:X]   = [158.mm, 0.mm, 28.mm, 0.mm]
      @@marges[:Y_G] = [158.mm, 0.mm, 28.mm, 0.mm]
      @@marges[:Y_D] = [0.mm, 0.mm, 0.mm, 0.mm]

    elsif rot180_angle_d && !rot180_angle_g
      puts "✅ CAS 180 D seulement"
      @@marges[:X180] = [0.mm, 158.mm, 0.mm, 28.mm]
    elsif rot180_angle_d && rot180_angle_g
      puts "✅ CAS 180 D+G"
      @@marges[:X180] = [158.mm, 158.mm, 28.mm, 28.mm]
    elsif !rot180_angle_d && rot180_angle_g
      puts "✅ CAS 180 G seulement"
      @@marges[:X180] = [0.mm, 0.mm, 28.mm, 0.mm]

    else
      puts "⚠️ CAS PAR DÉFAUT"
      @@marges[:X]   = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_G] = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_D] = [0.mm, 0.mm, 0.mm, 0.mm]
    end

    return @@marges
  end
  def self.calculer_marges_credence
    model = Sketchup.active_model
    entities = model.active_entities

    # 🔹 Récupérer tous les caissons Meuble Bas et Armoire de la scène
    caissons = entities.grep(Sketchup::Group).select { |g|
      ["Meuble Bas", "Armoire"].include?(g.get_attribute("CAISSON", "famille"))
    }

    if caissons.empty?
      UI.messagebox("Aucun meuble bas ou armoire dans la scène")
      return { gauche: 0.mm, droite: 0.mm }
    end

    # -----------------------------
    # Initialisation des flags
    # -----------------------------
    rot90_angle_d   = false
    rot0_angle_d    = false
    rot0_angle_g    = false
    rotm90_angle_g  = false
    rot180_angle_d  = false
    rot180_angle_g  = false

    # -----------------------------
    # Parcourir tous les caissons
    # -----------------------------
    caissons.each do |g|
      rot = g.get_attribute("CAISSON", "rotation", 0)
      rot_norm = normaliser_rotation(rot)
      type_ang = angle_type(g).to_sym  # assure un symbole

      # 🔹 Debug par caisson
      puts "DEBUG CAISSON: #{g.name} → rot=#{rot}, rot_norm=#{rot_norm}, angle=#{type_ang}"

      # Mettre à jour les flags
      case rot_norm
      when 90
        rot90_angle_d  = true if type_ang == :angle_d
      when 0
        rot0_angle_d   = true if type_ang == :angle_d
        rot0_angle_g   = true if type_ang == :angle_g
      when -90
        rotm90_angle_g = true if type_ang == :angle_g
      when 180
        rot180_angle_d = true if type_ang == :angle_d
        rot180_angle_g = true if type_ang == :angle_g
      end
    end


    # -----------------------------
    # Calcul des marges
    # -----------------------------
    marge_gauche = 0.mm
    marge_droite = 0.mm

    if rot0_angle_g && !rot0_angle_d && !rot90_angle_d && !rotm90_angle_g
      marge_gauche = 620.mm
    elsif rot90_angle_d && !rot0_angle_d && !rot0_angle_g && !rotm90_angle_g
      marge_gauche = 620.mm
    elsif rot0_angle_d && !rot0_angle_g && !rot90_angle_d && !rotm90_angle_g
      marge_droite = 620.mm
    elsif rotm90_angle_g && !rot0_angle_g && !rot0_angle_d && !rot90_angle_d
      marge_droite = 620.mm
    elsif (rot0_angle_g && (rot0_angle_d || rotm90_angle_g)) || (rot90_angle_d && (rot0_angle_d || rotm90_angle_g))
      marge_gauche = 620.mm
      marge_droite = 620.mm
    end

    puts "✅ MARGES → gauche=#{marge_gauche}, droite=#{marge_droite}"

    { gauche: marge_gauche, droite: marge_droite }
  end





  def self.creer_plan_ilot
    model = Sketchup.active_model
    ents  = model.entities
    sel   = model.selection

    # 🔹 filtrer uniquement les îlots
    caissons_ilot = sel.grep(Sketchup::Group)
                       .select { |g| g.get_attribute("CAISSON","famille") == "Meuble Ilot" }

    return UI.messagebox("Aucun meuble îlot sélectionné") if caissons_ilot.empty?

    # 🔹 Vérifier que toutes les rotations sont identiques
    rotations = caissons_ilot.map { |g| g.get_attribute("CAISSON","rotation",0) }.uniq
    if rotations.size > 1
      return UI.messagebox("Tous les îlots doivent avoir la même rotation !")
    end

    rotation_unique = rotations.first

    case rotation_unique
    when 0, 180
      marge_G_plan = 50.mm
      marge_D_plan = 50.mm
      marge_G_plinthe = -40.mm
      marge_D_plinthe = -40.mm
      marge_prof = (rotation_unique == 0 ? 0.mm : 150.mm)
      marge_prof2 = (rotation_unique == 0 ? 150.mm : 0)
      model.start_operation("Créer plinthe + plan (X)", true)

      # =====================================================
      # 🔹 CALCUL PLINTHE → BOUNDS
      # =====================================================
      y_vals = []
      x_min = nil
      x_max = nil

      caissons_ilot.each do |g|
        bbox = g.bounds
        x_min = bbox.min.x if x_min.nil? || bbox.min.x < x_min
        x_max = bbox.max.x if x_max.nil? || bbox.max.x > x_max
        y_vals << bbox.max.y
      end

      y_facade0 = y_vals.sum / y_vals.size
      y_facade  = y_facade0 + 10.mm   # léger recul sécurité

      # =====================================================
      # 🔹 CRÉATION PLINTHE
      # =====================================================
      g_plinthe = ents.add_group
      e = g_plinthe.entities

      p1P = Geom::Point3d.new(x_min - marge_G_plinthe, y_facade, 0)
      p2P = Geom::Point3d.new(x_max + marge_D_plinthe, y_facade, 0)
      p3P = p2P + [0, 0, HAUTEUR_PLINTHE]
      p4P = p1P + [0, 0, HAUTEUR_PLINTHE]

      face1 = e.add_face(p1P, p2P, p3P, p4P)
      face1.reverse! if face1.normal.y > 0
      face1.pushpull(EPAISSEUR_PLINTHE)
      g_plinthe.name = "Plinthe_continue_X"

      # =====================================================
      # 🍽️ PLAN DE TRAVAIL → ILOTS
      # =====================================================
      if caissons_ilot.any?
        x_min_plan = nil
        x_max_plan = nil
        profondeur_plan = 0

        caissons_ilot.each do |g|
          bbox = g.bounds
          x_min_plan = bbox.min.x if x_min_plan.nil? || bbox.min.x < x_min_plan
          x_max_plan = bbox.max.x if x_max_plan.nil? || bbox.max.x > x_max_plan
          profondeur_plan = g.get_attribute("CAISSON","profondeur", 570.mm)
        end

        g_plan_travail = ents.add_group
        e1 = g_plan_travail.entities

        p1PP = Geom::Point3d.new(x_min_plan - marge_G_plan, y_facade+marge_prof2, 870.mm)
        p2PP = Geom::Point3d.new(x_max_plan + marge_D_plan, y_facade+marge_prof2, 870.mm)
        p3PP = p2PP + [0, 0, 40.mm]
        p4PP = p1PP + [0, 0, 40.mm]

        faceP = e1.add_face(p1PP, p2PP, p3PP, p4PP)
        faceP.reverse! if faceP.normal.y > 0
        faceP.pushpull(profondeur_plan + Av_plan_trav + 10.mm+marge_prof+marge_prof2)

        # 🔹 Trou évier (si existant)
        caisson_evier = caissons_ilot.find { |g| g.get_attribute("CAISSON","type") == "bas_evierI"}
        if caisson_evier
          bbox = caisson_evier.bounds
          cx = (bbox.min.x + bbox.max.x) / 2
          cy = (bbox.min.y + bbox.max.y) / 2
          z_plan = 870.mm + 40.mm   # dessus du plan

          demi_L = PlintheBuilder.L_EV / 2
          demi_P = PlintheBuilder.P_EV / 2

          p1 = Geom::Point3d.new(cx - demi_L, cy - demi_P, z_plan)
          p2 = Geom::Point3d.new(cx + demi_L, cy - demi_P, z_plan)
          p3 = Geom::Point3d.new(cx + demi_L, cy + demi_P, z_plan)
          p4 = Geom::Point3d.new(cx - demi_L, cy + demi_P, z_plan)

          face_trou = e1.add_face(p1, p2, p3, p4)
          if face_trou
            face_trou.reverse! if face_trou.normal.z < 0
            face_trou.pushpull(-40.mm) # profondeur suffisante pour traverser le plan
          end
        end

        g_plan_travail.name = "Plan_continue_X"
      end

      model.commit_operation

    when 90
      # 🔹 ici tu peux ajouter la logique pour rotation 90
      marge_G_plan = 50.mm
      marge_D_plan = 50.mm
      marge_G_plinthe = -40.mm
      marge_D_plinthe = -40.mm
      # → ajouter la création plinthe et plan similaire mais adaptée à Y
      model.start_operation("Créer plinthe + plan (y)", true)
      # =====================================================
      # 🔹 CALCUL PLINTHE → BOUNDS (CORRIGÉ)
      # =====================================================

      largeur_reelle = 0
      x_vals = []
      y_min = nil
      y_max = nil

      caissons_ilot.each do |g|
        bbox = g.bounds

        largeur_reelle += bbox.max.y - bbox.min.y

        y_min = bbox.min.y if y_min.nil? || bbox.min.y < y_min
        y_max = bbox.max.y if y_max.nil? || bbox.max.y > y_max

        x_vals << bbox.min.x
      end

      x_ref_ar0  = x_vals.sum / x_vals.size
      x_ref_ar  = x_ref_ar0-10.mm

      # =====================================================
      # 🔹 CRÉATION PLINTHE
      # =====================================================
      g_plinthe = ents.add_group
      e = g_plinthe.entities

      p1P = Geom::Point3d.new(x_ref_ar, y_max + marge_D_plinthe,0)
      p2P = Geom::Point3d.new(x_ref_ar, y_min - marge_G_plinthe,0)
      p3P = p2P + [0, 0, HAUTEUR_PLINTHE]
      p4P = p1P + [0, 0, HAUTEUR_PLINTHE]

      face1 = e.add_face(p1P, p2P, p3P, p4P)
      face1.reverse! if face1.normal.x > 0
      face1.pushpull(-EPAISSEUR_PLINTHE)

      g_plinthe.name = "Plinthe_continue_Y_G"

      # =====================================================
      # 🍽️ PLAN DE TRAVAIL → MEUBLES BAS (BOUNDS)
      # =====================================================
      if caissons_ilot.any?

        largeur_reelle_PT = 0
        y_min_bas = nil
        y_max_bas = nil
        profondeur_bas = 0

        caissons_ilot.each do |g|
          bbox = g.bounds

          largeur_reelle_PT += bbox.max.y - bbox.min.y

          y_min_bas = bbox.min.y if y_min_bas.nil? || bbox.min.y < y_min_bas
          y_max_bas = bbox.max.y if y_max_bas.nil? || bbox.max.y > y_max_bas

          profondeur_bas = g.get_attribute("CAISSON","profondeur", 570.mm)
        end

        g_plan_travail = ents.add_group
        e1 = g_plan_travail.entities
        #30.mm avancement de plan de travail par rapport porte
        p1PP = Geom::Point3d.new(x_ref_ar-150.mm, y_max_bas + marge_D_plan,870.mm)
        p2PP = Geom::Point3d.new(x_ref_ar-150.mm, y_min_bas - marge_G_plan, 870.mm)
        p3PP = p2PP + [0, 0, 40.mm]
        p4PP = p1PP + [0, 0, 40.mm]

        faceP = e1.add_face(p1PP, p2PP, p3PP, p4PP)
        faceP.reverse! if faceP.normal.y > 0
        faceP.pushpull(-profondeur_bas -Av_plan_trav-10.mm-150.mm)
        caisson_evier = caissons_ilot.find { |g|
          g.get_attribute("CAISSON","type") == "bas_evierI"
        }
        if caisson_evier

          bbox = caisson_evier.bounds

          # centre évier (aligné au caisson)
          cx = (bbox.min.x + bbox.max.x) / 2
          cy = (bbox.min.y + bbox.max.y) / 2

          # position sur le plan (dessus du plan)
          z_plan = 870.mm + 40.mm   # dessus du plan
          demi_L = PlintheBuilder.L_EV / 2
          demi_P = PlintheBuilder.P_EV / 2

          p1 = Geom::Point3d.new(cx - demi_P, cy - demi_L, z_plan)
          p2 = Geom::Point3d.new(cx + demi_P, cy - demi_L, z_plan)
          p3 = Geom::Point3d.new(cx + demi_P, cy + demi_L, z_plan)
          p4 = Geom::Point3d.new(cx - demi_P, cy + demi_L, z_plan)

          face_trou = e1.add_face(p1, p2, p3, p4)

          if face_trou
            face_trou.reverse! if face_trou.normal.z < 0
            face_trou.pushpull(-40.mm) # profondeur suffisante pour traverser le plan
          end
        end

        g_plan_travail.name = "Plan_continue_Y_G"
      end

      model.commit_operation

    when -90
      # ici tu peux adapter si tu veux des marges différentes
      marge_G_plan = 50.mm
      marge_D_plan = 50.mm
      marge_G_plinthe = -40.mm
      marge_D_plinthe = -40.mm
      model.start_operation("Créer plinthe + plan (YD)", true)

      # =====================================================
      # 🔹 CALCUL PLINTHE → BOUNDS
      # =====================================================
      largeur_reelle = 0
      x_vals = []
      y_min = nil
      y_max = nil

      caissons_ilot.each do |g|
        bbox = g.bounds

        largeur_reelle += bbox.max.y - bbox.min.y

        y_min = bbox.min.y if y_min.nil? || bbox.min.y < y_min
        y_max = bbox.max.y if y_max.nil? || bbox.max.y > y_max

        x_vals << bbox.max.x
      end

      x_ref_ar0 = x_vals.sum / x_vals.size
      x_ref_ar  = x_ref_ar0 + 10.mm

      # =====================================================
      # 🔹 CRÉATION PLINTHE
      # =====================================================
      g_plinthe = ents.add_group
      e = g_plinthe.entities

      p1P = Geom::Point3d.new(x_ref_ar, y_min - marge_D_plinthe, 0)
      p2P = Geom::Point3d.new(x_ref_ar, y_max + marge_G_plinthe, 0)
      p3P = p2P + [0, 0, HAUTEUR_PLINTHE]
      p4P = p1P + [0, 0, HAUTEUR_PLINTHE]

      face1 = e.add_face(p1P, p2P, p3P, p4P)
      face1.reverse! if face1.normal.x < 0
      face1.pushpull(-EPAISSEUR_PLINTHE)

      g_plinthe.name = "Plinthe_continue_Y_D"

      # =====================================================
      # 🍽️ PLAN DE TRAVAIL → MEUBLES BAS
      # =====================================================
      if caissons_ilot.any?

        largeur_reelle_PT = 0
        y_min_bas = nil
        y_max_bas = nil
        profondeur_bas = 0

        caissons_ilot.each do |g|
          bbox = g.bounds

          largeur_reelle_PT += bbox.max.y - bbox.min.y

          y_min_bas = bbox.min.y if y_min_bas.nil? || bbox.min.y < y_min_bas
          y_max_bas = bbox.max.y if y_max_bas.nil? || bbox.max.y > y_max_bas

          profondeur_bas = g.get_attribute("CAISSON","profondeur", 570.mm)
        end

        g_plan_travail = ents.add_group
        e1 = g_plan_travail.entities

        p1PP = Geom::Point3d.new(x_ref_ar+150.mm, y_min_bas - marge_D_plan, 870.mm)
        p2PP = Geom::Point3d.new(x_ref_ar+150.mm, y_max_bas + marge_G_plan, 870.mm)
        p3PP = p2PP + [0, 0, 40.mm]
        p4PP = p1PP + [0, 0, 40.mm]

        faceP = e1.add_face(p1PP, p2PP, p3PP, p4PP)
        faceP.reverse! if faceP.normal.y < 0
        faceP.pushpull(-profondeur_bas - Av_plan_trav - 10.mm-150.mm)

        caisson_evier = caissons_ilot.find { |g|
          g.get_attribute("CAISSON","type") == "bas_evierI"
        }
        if caisson_evier

          bbox = caisson_evier.bounds

          # centre évier (aligné au caisson)
          cx = (bbox.min.x + bbox.max.x) / 2
          cy = (bbox.min.y + bbox.max.y) / 2

          # position sur le plan (dessus du plan)
          z_plan = 870.mm + 40.mm   # dessus du plan
          demi_L = PlintheBuilder.L_EV / 2
          demi_P = PlintheBuilder.P_EV / 2

          p1 = Geom::Point3d.new(cx - demi_P, cy - demi_L, z_plan)
          p2 = Geom::Point3d.new(cx + demi_P, cy - demi_L, z_plan)
          p3 = Geom::Point3d.new(cx + demi_P, cy + demi_L, z_plan)
          p4 = Geom::Point3d.new(cx - demi_P, cy + demi_L, z_plan)

          face_trou = e1.add_face(p1, p2, p3, p4)

          if face_trou
            face_trou.reverse! if face_trou.normal.z < 0
            face_trou.pushpull(-40.mm) # profondeur suffisante pour traverser le plan
          end
        end

        g_plan_travail.name = "Plan_continue_Y_D"
      end

      model.commit_operation
    else
      # valeurs par défaut
      marge_G_plan = 50.mm
      marge_D_plan = 50.mm
      marge_G_plinthe = -40.mm
      marge_D_plinthe = -40.mm
    end

    # =====================================================
    # 🎨 TEXTURE PLAN DE TRAVAIL
    # =====================================================
    model = Sketchup.active_model
    mats  = model.materials

    mat_plan = mats["PLAN_TRAVAIL"]
    unless mat_plan
      mat_plan = mats.add("PLAN_TRAVAIL")

      texture_path = "C:/Users/pc/Documents/SketchUp/texture/plan_travail.jpg"
      if File.exist?(texture_path)
        mat_plan.texture = texture_path

        # 📐 échelle réelle (ex: 600x600 mm)
        mat_plan.texture.size = [600.mm, 600.mm]
      else
        mat_plan.color = Sketchup::Color.new(120, 120, 120)
        puts "⚠️ Texture plan de travail introuvable"
      end
    end
    g_plan_travail.entities.each do |ent|
      next unless ent.is_a?(Sketchup::Face)

      ent.material = mat_plan
      ent.back_material = mat_plan
    end
    #=======================================================
  end

  def self.precharger
    model = Sketchup.active_model
    return unless model

    defs = model.definitions
    puts "⏳ Préchargement des lumières..."

    FILES.each do |nom, fichier|
      path = File.join(BASE, fichier)

      if File.exist?(path)
        def_name = File.basename(fichier, ".skp")

        if defs[def_name]
          puts "ℹ️ #{fichier} déjà chargé."
        else
          begin
            defs.load(path)
            puts "✅ #{fichier} chargé."
          rescue => e
            puts "⚠️ Erreur chargement #{fichier} : #{e.message}"
          end
        end
      else
        puts "❌ Fichier lumiere introuvable : #{path}"
      end
    end

    puts "✅ Préchargement terminé"
  end


end

# joue de finition 2eme etages
# ======================================================
# 🔹 PLINTHE BUILDER – CLASSE UNIQUE
# ======================================================
class Joue_fileurBuilder

  # ---------- CONSTANTES ----------
  HAUTEUR_FILEUR   = 60.mm
  EPAISSEUR_FILEUR = 18.mm
  PROFONDEUR        = 570.mm

  RECUL_Y_G =  40.mm
  RECUL_Y_D =  40.mm
  RECUL_X   =  40.mm
  Av_plan_trav=50.mm

  @@marges = {
    X:    [0.mm, 0.mm, 0.mm, 0.mm],
    Y_G:  [0.mm, 0.mm, 0.mm, 0.mm],
    Y_D:  [0.mm, 0.mm, 0.mm, 0.mm]
  }
  # ---------- DISPATCH ----------

  def self.creer(mode)
    case mode
    when :X
      sel = Sketchup.active_model.selection
      caissons = sel.grep(Sketchup::Group).select { |g|
        ["Meuble Haut", "Armoire"].include?(g.get_attribute("CAISSON","famille"))
      }
      if caissons.empty?
        UI.messagebox("Aucun meuble haut ou armoire sélectionné")
      else
        # 🔹 Détecter les rotations présentes
        analyse_et_appliquer_regles
        rotations = caissons.map { |g| g.get_attribute("CAISSON","rotation",0) }.uniq
        test_selection_rot_0    if rotations.include?(0)
        test_selection_rot_90   if rotations.include?(90)
        test_selection_rot_m90  if rotations.include?(-90)
      end
    when :XG
      creer_X(0.mm, 0.mm, 50.mm, 50.mm)
    else
      UI.messagebox("Mode inconnu : #{mode}")
    end
  end

  # ==========================================
  # 🔹 méthode d'accès aux marges
  # ==========================================
  def self.marges
    @@marges
  end

  # ==================================================
  # 🔹 MÉTHODE GÉNÉRIQUE DE TEST PAR ROTATION
  # ==================================================
  def self.test_selection_rot(rot_voulu)
    model = Sketchup.active_model
    sel   = model.selection

    caissons = model.entities.grep(Sketchup::Group)
                    .select { |g|
                      ["Meuble Haut", "Armoire"].include?(
                        g.get_attribute("CAISSON", "famille")
                      )
                    }

    return nil if caissons.empty?

    caissons_rot = caissons.select { |g|
      g.get_attribute("CAISSON", "rotation", 0) == rot_voulu
    }

    return nil if caissons_rot.empty?

    puts "=== TEST ROTATION #{rot_voulu} ==="
    puts "Nombre de caissons : #{caissons_rot.size}"

    sel.clear
    caissons_rot.each { |g| sel.add(g) }

    true
  end


  # ==================================================
  # 🔹 MÉTHODES DE TEST SIMPLES
  # ==================================================
  def self.test_selection_rot_0
    test_selection_rot(0)
    creer_X(*self.marges[:X])

  end

  def self.test_selection_rot_90
    test_selection_rot(90)
    creer_Y_G(*self.marges[:Y_G])

  end

  def self.test_selection_rot_m90
    test_selection_rot(-90)
    creer_Y_D(*self.marges[:Y_D])
  end

  # ==================================================
  # 🔹 PLINTHE X (FAÇADE)
  # ==================================================
  def self.creer_X(marge_D_plinthe, marge_G_plinthe, marge_D_plan, marge_G_plan)

    model = Sketchup.active_model
    ents  = model.entities
    sel   = model.selection

    # ==================================================
    # 🔹 Récupération globale des caissons
    # ==================================================
    caissons_globaux = ents.grep(Sketchup::Group)
    return UI.messagebox("Aucun caisson trouvé dans le modèle") if caissons_globaux.empty?

    # 🔹 Détection des références
    haut2 = caissons_globaux.find { |g| g.get_attribute("CAISSON","famille") == "Meuble Haut2" }
    haut1 = caissons_globaux.find { |g| g.get_attribute("CAISSON","famille") == "Meuble Haut" }

    return UI.messagebox("Aucun Meuble Haut2 trouvé dans le modèle") unless haut2
    return UI.messagebox("Aucun Meuble Haut trouvé dans le modèle")  unless haut1

    # ==================================================
    # 🔹 Références Z et profondeur
    # ==================================================

    z_depart      = haut2.bounds.max.z     # départ fileur = haut du Haut2
    z_depart_h1   = haut1.bounds.max.z     # départ joue finition
    prof_H2       = haut2.bounds.max.y     # profondeur du Haut2
    hauteur_piece = $piece_data[:hauteur]-150.mm
    hauteur_fileur = hauteur_piece-z_depart
    # ==================================================
    # 🔹 Caissons sélectionnés
    # ==================================================
    caissons = sel.grep(Sketchup::Group)
                  .select { |g| g.get_attribute("CAISSON","type") }

    return UI.messagebox("Sélectionne des caissons") if caissons.empty?

    # 🔹 Meubles hauts uniquement (joue finition)
    caissons_haut = caissons.select { |g|
      g.get_attribute("CAISSON","famille") == "Meuble Haut"
    }

    model.start_operation("Créer plinthe + plan (X)", true)

    # ==================================================
    # 🔹 CALCUL DES LIMITES X
    # ==================================================
    x_min = nil
    x_max = nil

    caissons.each do |g|
      bbox = g.bounds
      x_min = bbox.min.x if x_min.nil? || bbox.min.x < x_min
      x_max = bbox.max.x if x_max.nil? || bbox.max.x > x_max
    end

    # 🔹 Position façade (Y)
    y_max_caissons = caissons.map { |g| g.bounds.max.y }.max
    y_facade = y_max_caissons - prof_H2 + 40.mm

    # ==================================================
    # 🔹 CRÉATION FILEUR CONTINU
    # ==================================================
    g_plinthe = ents.add_group
    e = g_plinthe.entities

    p1 = Geom::Point3d.new(x_min, y_facade, z_depart)
    p2 = Geom::Point3d.new(x_max, y_facade, z_depart)
    p3 = p2 + [0, 0, hauteur_fileur]
    p4 = p1 + [0, 0, hauteur_fileur]

    face = e.add_face(p1, p2, p3, p4)
    face.reverse! if face.normal.y > 0
    face.pushpull(EPAISSEUR_FILEUR)

    g_plinthe.name = "Fileur_continue_X"

    # ==================================================
    # 🔹 JOUE DE FINITION – MEUBLES HAUT
    # ==================================================
    if caissons_haut.any?

      x_min_h = nil
      x_max_h = nil

      caissons_haut.each do |g|
        bbox = g.bounds
        x_min_h = bbox.min.x if x_min_h.nil? || bbox.min.x < x_min_h
        x_max_h = bbox.max.x if x_max_h.nil? || bbox.max.x > x_max_h
      end

      g_joue = ents.add_group
      e1 = g_joue.entities

      p1 = Geom::Point3d.new(x_min_h, y_facade - 20.mm, z_depart_h1)
      p2 = Geom::Point3d.new(x_max_h, y_facade - 20.mm, z_depart_h1)
      p3 = p2 + [0, 0, 18.mm]
      p4 = p1 + [0, 0, 18.mm]

      face = e1.add_face(p1, p2, p3, p4)
      face.reverse! if face.normal.y > 0
      face.pushpull(-prof_H2 + 22.mm)

      g_joue.name = "joue_finition_bas_X"
    end

    model.commit_operation
  end

  def self.creer_Y_G(marge_D_plinthe, marge_G_plinthe, marge_D_plan, marge_G_plan)

    model = Sketchup.active_model
    ents  = model.entities
    sel   = model.selection

    # ==================================================
    # 🔹 Caissons sélectionnés
    # ==================================================
    caissons = sel.grep(Sketchup::Group)
                  .select { |g| g.get_attribute("CAISSON","type") }

    return UI.messagebox("Sélectionne des caissons") if caissons.empty?

    # ==================================================
    # 🔹 Références globales
    # ==================================================
    caissons_globaux = ents.grep(Sketchup::Group)

    haut2 = caissons_globaux.find { |g|
      g.get_attribute("CAISSON","famille") == "Meuble Haut2"
    }

    haut1 = caissons_globaux.find { |g|
      g.get_attribute("CAISSON","famille") == "Meuble Haut"
    }

    return UI.messagebox("Aucun Meuble Haut2 trouvé") unless haut2
    return UI.messagebox("Aucun Meuble Haut trouvé")  unless haut1

    z_depart_fileur = haut2.bounds.max.z
    z_depart_joue   = haut1.bounds.max.z
    profondeur_H2   = haut2.bounds.min.x   # 🔥 côté gauche → min.y
    hauteur_piece = $piece_data[:hauteur]-150.mm
    hauteur_fileur = hauteur_piece-z_depart
    # ==================================================
    # 🔹 CALCUL LIMITES Y + X RÉFÉRENCE
    # ==================================================
    y_min = nil
    y_max = nil
    x_vals = []

    caissons.each do |g|
      bbox = g.bounds

      y_min = bbox.min.y if y_min.nil? || bbox.min.y < y_min
      y_max = bbox.max.y if y_max.nil? || bbox.max.y > y_max

      x_vals << bbox.min.x   # 🔥 gauche → min.x
    end

    x_ref = (x_vals.sum / x_vals.size)

    model.start_operation("Créer fileur + joue (Y gauche)", true)

    # ==================================================
    # 🔹 FILEUR CONTINU Y GAUCHE
    # ==================================================
    g_fileur = ents.add_group
    e = g_fileur.entities

    p1 = Geom::Point3d.new(600.mm, y_min, z_depart_fileur)
    p2 = Geom::Point3d.new(600.mm, y_max, z_depart_fileur)
    p3 = p2 + [0, 0, hauteur_fileur]
    p4 = p1 + [0, 0, hauteur_fileur]

    face = e.add_face(p1, p2, p3, p4)
    face.reverse! if face.normal.x > 0
    face.pushpull(EPAISSEUR_FILEUR)

    g_fileur.name = "Fileur_continu_Y_G"

    # ==================================================
    # 🔹 JOUE DE FINITION – MEUBLES HAUT
    # ==================================================
    caissons_haut = caissons.select { |g|
      g.get_attribute("CAISSON","famille") == "Meuble Haut"
    }

    if caissons_haut.any?

      y_min_h = nil
      y_max_h = nil

      caissons_haut.each do |g|
        bbox = g.bounds
        y_min_h = bbox.min.y if y_min_h.nil? || bbox.min.y < y_min_h
        y_max_h = bbox.max.y if y_max_h.nil? || bbox.max.y > y_max_h
      end

      g_joue = ents.add_group
      e1 = g_joue.entities

      p1 = Geom::Point3d.new(x_ref , y_min_h, z_depart_joue)
      p2 = Geom::Point3d.new(x_ref, y_max_h, z_depart_joue)
      p3 = p2 + [0, 0, 18.mm]
      p4 = p1 + [0, 0, 18.mm]

      face = e1.add_face(p1, p2, p3, p4)
      face.reverse! if face.normal.x > 0
      face.pushpull(-600.mm )

      g_joue.name = "Joue_finition_Y_G"
    end

    model.commit_operation
  end


  # ==================================================
  # 🔹 PLINTHE Y DROITE (CODE IDENTIQUE)
  # ==================================================
  # ==================================================
  # 🔹 FILEUR + JOUE DE FINITION – Y DROITE
  # ==================================================
  def self.creer_Y_D(marge_D_plinthe, marge_G_plinthe, marge_D_plan, marge_G_plan)

    model = Sketchup.active_model
    ents  = model.entities
    sel   = model.selection

    # ==================================================
    # 🔹 Caissons sélectionnés
    # ==================================================
    caissons = sel.grep(Sketchup::Group)
                  .select { |g| g.get_attribute("CAISSON","type") }

    return UI.messagebox("Sélectionne des caissons") if caissons.empty?

    # ==================================================
    # 🔹 Références globales
    # ==================================================
    caissons_globaux = ents.grep(Sketchup::Group)

    haut2 = caissons_globaux.find { |g| g.get_attribute("CAISSON","famille") == "Meuble Haut2" }
    haut1 = caissons_globaux.find { |g| g.get_attribute("CAISSON","famille") == "Meuble Haut" }

    return UI.messagebox("Aucun Meuble Haut2 trouvé") unless haut2
    return UI.messagebox("Aucun Meuble Haut trouvé")  unless haut1

    z_depart_fileur = haut2.bounds.max.z
    z_depart_joue   = haut1.bounds.max.z
    profondeur_H2   = haut2.bounds.max.y
    hauteur_piece = $piece_data[:hauteur]-150.mm
    hauteur_fileur = hauteur_piece-z_depart
    # ==================================================
    # 🔹 CALCUL LIMITES Y + X RÉFÉRENCE
    # ==================================================
    y_min = nil
    y_max = nil
    x_vals = []

    caissons.each do |g|
      bbox = g.bounds
      y_min = bbox.min.y if y_min.nil? || bbox.min.y < y_min
      y_max = bbox.max.y if y_max.nil? || bbox.max.y > y_max
      x_vals << bbox.max.x
    end

    x_ref = (x_vals.sum / x_vals.size)

    model.start_operation("Créer fileur + joue (Y droite)", true)

    # ==================================================
    # 🔹 FILEUR CONTINU Y DROITE
    # ==================================================
    g_fileur = ents.add_group
    e = g_fileur.entities

    p1 = Geom::Point3d.new(x_ref-profondeur_H2+40.mm, y_min , z_depart_fileur)
    p2 = Geom::Point3d.new(x_ref-profondeur_H2+40.mm, y_max , z_depart_fileur)
    p3 = p2 + [0, 0, hauteur_fileur]
    p4 = p1 + [0, 0, hauteur_fileur]

    face = e.add_face(p1, p2, p3, p4)
    face.reverse! if face.normal.x < 0
    face.pushpull(-EPAISSEUR_FILEUR)

    g_fileur.name = "Fileur_continu_Y_D"

    # ==================================================
    # 🔹 JOUE DE FINITION – MEUBLES HAUT
    # ==================================================
    caissons_haut = caissons.select { |g|
      g.get_attribute("CAISSON","famille") == "Meuble Haut"
    }

    if caissons_haut.any?

      y_min_h = nil
      y_max_h = nil

      caissons_haut.each do |g|
        bbox = g.bounds
        y_min_h = bbox.min.y if y_min_h.nil? || bbox.min.y < y_min_h
        y_max_h = bbox.max.y if y_max_h.nil? || bbox.max.y > y_max_h
      end

      g_joue = ents.add_group
      e1 = g_joue.entities

      p1 = Geom::Point3d.new(x_ref - 10.mm, y_min_h, z_depart_joue)
      p2 = Geom::Point3d.new(x_ref - 10.mm, y_max_h, z_depart_joue)
      p3 = p2 + [0, 0, 18.mm]
      p4 = p1 + [0, 0, 18.mm]

      face = e1.add_face(p1, p2, p3, p4)
      face.reverse! if face.normal.x < 0
      face.pushpull(-profondeur_H2 + 22.mm)
      g_joue.name = "Joue_finition_Y_D"
    end

    model.commit_operation
  end

  # ==========================================
  # 🔹 DÉTECTION TYPE D’ANGLE
  # ==========================================
  def self.angle_type(g)
    type = g.get_attribute("CAISSON","type","").downcase
    return :angle_d if type.include?("angle_d")
    return :angle_g if type.include?("angle_g")
    :standard
  end

  # ==========================================
  # 🔹 ANALYSE + APPLICATION DES RÈGLES
  # ==========================================
  def self.analyse_et_appliquer_regles
    model = Sketchup.active_model
    sel   = model.selection

    caissons = sel.grep(Sketchup::Group).select { |g|
      ["Meuble Haut", "Armoire"].include?(g.get_attribute("CAISSON","famille"))
    }

    return UI.messagebox("Sélectionne des meubles haut ou armoires") if caissons.empty?

    # -----------------------------
    # GROUPER PAR ROTATION
    # -----------------------------
    groupes = caissons.group_by { |g| g.get_attribute("CAISSON","rotation", 0) }

    # -----------------------------
    # FLAGS D’ANGLE PAR ROTATION
    # -----------------------------
    rot90_angle_d  = false
    rot0_angle_d   = false
    rot0_angle_g   = false
    rotm90_angle_g = false

    groupes.each do |rot, list|
      list.each do |g|
        case rot
        when 90
          rot90_angle_d  = true if angle_type(g) == :angle_d
        when 0
          rot0_angle_d   = true if angle_type(g) == :angle_d
          rot0_angle_g   = true if angle_type(g) == :angle_g
        when -90
          rotm90_angle_g = true if angle_type(g) == :angle_g
        end
      end
    end

    # ---- CAS 1 ----
    if rot90_angle_d && !rot0_angle_d && !rot0_angle_g && !rotm90_angle_g
      @@marges[:X]   = [0.mm, 158.mm, 0.mm, 28.mm]
      @@marges[:Y_G] = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_D] = [0.mm, 0.mm, 0.mm, 0.mm]

      # ---- CAS 2 ----
    elsif rot90_angle_d && !rot0_angle_d && !rot0_angle_g && rotm90_angle_g
      @@marges[:X]   = [158.mm, 158.mm, 28.mm, 28.mm]
      @@marges[:Y_G] = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_D] = [0.mm, 0.mm, 0.mm, 0.mm]


      # ---- CAS 3 ----
    elsif rot90_angle_d && rot0_angle_d && !rotm90_angle_g
      @@marges[:X]   = [0.mm, 158.mm, 0.mm, 28.mm]
      @@marges[:Y_G] = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_D] = [0.mm, 158.mm, 0.mm, 28.mm]


      # ---- CAS 4 ----
    elsif !rot90_angle_d && !rot0_angle_d && !rot0_angle_g && !rotm90_angle_g
      @@marges[:X]   = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_G] = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_D] = [0.mm, 0.mm, 0.mm, 0.mm]


      # ---- CAS 5 ----
    elsif !rot90_angle_d && !rot0_angle_d && !rot0_angle_g && rotm90_angle_g
      @@marges[:X]   = [158.mm, 0.mm, 28.mm, 0.mm]
      @@marges[:Y_G] = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_D] = [0.mm, 0.mm, 0.mm, 0.mm]


      # ---- CAS 6 ----
    elsif !rot90_angle_d && rot0_angle_d && !rotm90_angle_g
      @@marges[:X]   = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_G] = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_D] = [0.mm, 158.mm, 0.mm, 28.mm]


      # ---- CAS 7 ----
    elsif !rot90_angle_d && rot0_angle_d && rotm90_angle_g
      @@marges[:X]   = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_G] = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_D] = [0.mm, 158.mm, 0.mm, 28.mm]


      # ---- CAS 8 ----
    elsif !rot90_angle_d && rot0_angle_d && rot0_angle_g && !rotm90_angle_g
      @@marges[:X]   = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_D] = [0.mm, 158.mm, 0.mm, 28.mm]
      @@marges[:Y_G] = [158.mm, 0.mm, 28.mm, 0.mm]
      # ---- CAS 9 ----
    elsif !rot90_angle_d && rot0_angle_g && !rotm90_angle_g
      @@marges[:X]   = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_G] = [158.mm, 0.mm, 28.mm, 0.mm]
      @@marges[:Y_D] = [0.mm, 0.mm, 0.mm, 0.mm]

    else
      # Valeur par défaut
      @@marges[:X]   = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_G] = [0.mm, 0.mm, 0.mm, 0.mm]
      @@marges[:Y_D] = [0.mm, 0.mm, 0.mm, 0.mm]
    end

    return @@marges
  end

end
#**************************************electromenager********************************************************
# ======================================================
# 🔹 electromenager  BUILDER – CLASSE UNIQUE
# ======================================================
class ElectromenagerBuilder

  BASE = "C:/Users/pc/Documents/SketchUp/electromenager/".freeze

  def self.style_actuel
    $CUISINE_STYLE || @style_actuel || :moderne
  end

  # =====================================================
  # 📁 FICHIERS PAR STYLE
  # =====================================================
  FILES = {
    rustique: {
      evier:      "evier_classique.skp",
      four:       "four_classique.skp",
      four_mo:       "four_mo_classique.skp",
      four_bas:   "four_bas.skp",
      lv:         "lave_vaisselle.skp",
      ll:         "lave_linge.skp",
      hotte_cassquette_900:      "hotte_cassquette_900.skp",
      hotte_cassquette_600:      "hotte_cassquette_600.skp",
      hotte_deco_900: "hotte_deco_900.skp",
      hotte_deco_600: "hotte_deco_600.skp",
      plaque_900:      "plaque_classique_900.skp",
      plaque_600:      "plaque_classique_600.skp",
      ref_900:    "ref_class_900.skp",
      ref_800:    "ref_class_800.skp",
      ref_700:    "ref_class_700.skp",
      ref_600:    "ref_class_600.skp",
      verre:      "verre.skp",
      assiette:   "assiette.skp",
      lustre:      "lustre_class.skp",
      vase:        "vase.skp",
      verre_renverse:"verre_renverse.skp",
      deco:          "verre_cafe.skp",
      deco2:         "deco2.skp",
      deco3:         "deco3.skp",
      cafeterie:     "cafeterie.skp"
    },

    moderne: {
      evier:      "evier_moderne.skp",
      four:       "four_moderne.skp",
      four_mo:       "four_mo_moderne.skp",
      four_bas:   "four_bas.skp",
      lv:         "lave_vaisselle.skp",
      ll:         "lave_linge.skp",
      hotte_900:      "hotte_cassquette_900.skp",
      hotte_600:      "hotte_cassquette_600.skp",
      hotte_deco_900: "hotte_deco_900.skp",
      hotte_deco_600: "hotte_deco_600.skp",
      plaque_900:      "plaque_moderne_900.skp",
      plaque_600:      "plaque_moderne_600.skp",
      ref_900:    "ref_moderne_900.skp",
      ref_800:    "ref_moderne_800.skp",
      ref_700:    "ref_moderne_700.skp",
      ref_600:    "ref_moderne_600.skp",
      verre:        "verre.skp",
      assiette:     "assiette.skp",
      lustre:      "lustre_moderne.skp",
      vase:        "vase.skp",
      verre_renverse:"verre_renverse.skp",
      deco:          "verre_cafe.skp",
      deco2:         "deco2.skp",
      deco3:         "deco3.skp",
      cafeterie:     "cafeterie.skp"
    }
  }.freeze

  # =====================================================
  # 📦 GROUPE GLOBAL
  # =====================================================
  def self.groupe_electromenager
    model = Sketchup.active_model
    grp = model.entities.grep(Sketchup::Group)
               .find { |g| g.name == "ELECTROMENAGER" }

    grp ||= model.entities.add_group.tap { |g| g.name = "ELECTROMENAGER" }
  end

  # =====================================================
  # 📁 CHEMIN FICHIER
  # =====================================================
  def self.fichier(type)
    style = style_actuel
    style_files = FILES[style]

    unless style_files
      UI.messagebox("Style électroménager inconnu : #{style}")
      return nil
    end

    fichier = style_files[type]

    unless fichier
      puts "⛔ Aucun fichier pour #{type} (style #{style})"
      return nil
    end

    File.join(BASE, fichier)
  end
  def self.creer_electromenager
    unless $CUISINE_STYLE
      UI.messagebox("⚠️ Choisissez d’abord le STYLE de la cuisine")
      return
    end
    Sketchup.active_model.selection.clear
    traiter_tous_les_caissons
  end

  # =====================================================
  # 🚀 TRAITEMENT GLOBAL AUTO
  # =====================================================
  def self.traiter_tous_les_caissons
    model = Sketchup.active_model

    caissons = model.entities.grep(Sketchup::Group).select { |g|
      g.get_attribute("CAISSON", "type")
    }

    caissons.each { |c| traiter_caisson(c) }
  end

  # =====================================================
  # 🔍 ANALYSE CAISSON
  # =====================================================
  def self.traiter_caisson(caisson)
    type = caisson.get_attribute("CAISSON", "type", "").downcase
    dims = caisson ? dims_caisson(caisson) : { l: 600.mm, p: 600.mm, h: 720.mm }
    l = dims[:l]
    p = dims[:p]
    case type
    when "bas_evier"
      importer(caisson, :evier)

    when "bas_four"
      importer(caisson, :four_bas)

    when "armoire four+micro","armoire four+micro 2t","armoire four+micro 2p" ,
      "armoire four+micro 2p3t","armoire four+micro 2p2t"
      importer(caisson, :four_mo)

    when "armoire four","armoire four 2t","armoire four 2p"
      importer(caisson, :four)

    when "lave_vaisselle"
      remplacer_caisson(caisson, :lv)

    when "lave_linge"
      remplacer_caisson(caisson, :ll)

    when "haut_ref"
      if l >= 900.mm
        importer(caisson, :ref_900)
      elsif l >= 800.mm
        importer(caisson, :ref_800)
      elsif l >= 700.mm
        importer(caisson, :ref_700)
      else
        importer(caisson, :ref_600)
      end

    when "hotte decorative"
      if l >= 900.mm
        remplacer_caisson(caisson, :hotte_deco_900)
      else
        remplacer_caisson(caisson, :hotte_deco_600)
      end

    when /hotte/
      if l >= 900.mm
        importer(caisson, :hotte_900)
      else
        importer(caisson, :hotte_600)
      end
    end
  end
  # =====================================================
  # 🔥 PLAQUE GAZ (CAISSON SÉLECTIONNÉ)
  # =====================================================
  def self.placer_plaque_sur_selection
    sel = Sketchup.active_model.selection
    if sel.empty?
      UI.messagebox("Sélectionne un caisson bas")
      return
    end

    caisson = sel.first
    largeur = caisson.get_attribute("CAISSON", "largeur", 600.mm)
    if largeur >= 700.mm
      importer(caisson, :plaque_900)
    else
      importer(caisson, :plaque_600)
    end
  end

  # =====================================================
  # 🔥 decor3 (CAISSON SÉLECTIONNÉ)
  # =====================================================
  def self.placer_deco3
    sel = Sketchup.active_model.selection
    if sel.empty?
      UI.messagebox("Sélectionne un caisson bas")
      return
    end
    caisson = sel.first
    importer(caisson, :deco3)

  end
  # =====================================================
  # 🔥 verre et assiette  (CAISSON SÉLECTIONNÉ)
  # =====================================================
  def self.placer_verres_assiettes_sur_selection
    sel = Sketchup.active_model.selection

    if sel.empty?
      UI.messagebox("Sélectionne un caisson")
      return
    end

    caisson = sel.first
    type = caisson.get_attribute("CAISSON", "type", "").downcase

    # 🔴 CAS PARTICULIER : COIN CAFÉ
    if type == "coin_cafe"
      placer_coin_cafe(caisson)
      return
    end
    # 🔹 RÈGLES ÉTAGÈRES PAR TYPE
    etageres_par_type = {
      "1hvg"   => 2,
      "2hvg"   => 2,
      "1hvg4"  => 2,
      "2hvg4"  => 2,
      "1hvg4d" => 2,
      "2hvg4d" => 2,
      "armoire vitree"=> 3,
      "1hal"=> 1,
      "2hal"=> 1,
      "1hv"=> 1,
      "2hv"=> 1,
      "1pr1prv"=> 1,
      "1pral1pral"=> 1,
      "1pr1pral"=> 1,
      "h_angle_d1pr1prv"=> 1,
      "h_angle_g1pr1prv"=> 1,
      "d1hal"=> 1,
      "d2hal"=> 1,
      "d1hv"=> 1,
      "d2hv"=> 1,
      "d1hvp"=> 1,
      "d2hvp"=>1,
      "colonne niche"=>4


    }

    nb_etageres = etageres_par_type[type]

    unless nb_etageres
      UI.messagebox("Ce caisson ne supporte pas verres / assiettes")
      return
    end

    placer_verres_et_assiettes(caisson, nb_etageres)
  end
  def self.placer_coin_cafe(caisson)
    ep = 18.mm
    largeur_verre_renverse = 105.mm
    largeur_cafeterie = 350.mm
    largeur_deco = 365.mm
    largeur_deco2 = 230.mm
    marge_y_cafeterie    = 30.mm   # distance devant la façade
    marge_y_deco = 320.mm
    marge_verre_renverse=20.mm

    dims = dims_caisson(caisson)
    l = caisson.get_attribute("CAISSON", "largeur", 600.mm)
    h = caisson.get_attribute("CAISSON", "hauteur", 720.mm)
    puts "Dimensions caisson → Largeur: #{l} mm, Hauteur: #{h} mm"
    largeur_vide = l - 2 * ep
    grp = groupe_electromenager
    ents = grp.entities
    # z de base du volume (au-dessus du socle + volumes précédents)
    z_cafeterie = ep
    z_deco = 2*ep+500.mm
    z_deco2 =z_deco+ep+200.mm
    z_verre=h-198.mm-211.mm
    placer_cafeterie(ents, caisson, largeur_vide, z_cafeterie, ep, largeur_cafeterie, marge_y_cafeterie)
    placer_deco(ents, caisson, largeur_vide, z_deco, ep, largeur_deco, marge_y_deco)
    placer_deco2(ents, caisson, largeur_vide, z_deco2, ep, largeur_deco2, marge_y_deco)
    placer_verre_renverse(ents, caisson, largeur_vide, z_verre, ep, largeur_verre_renverse, marge_verre_renverse)
  end
  def self.placer_cafeterie(entities, caisson, largeur_vide, z, ep, largeur_verre, marge_y)
    chemin = fichier(:cafeterie)
    return UI.messagebox("Fichier manquant : cafeterie") unless chemin

    name = File.basename(chemin, ".skp")
    defn = Sketchup.active_model.definitions[name]

    unless defn
      UI.messagebox("❌ Composant cafeterie non préchargé : #{name}")
      return
    end

    ep_mm = ep.to_mm
    marge_y_mm = marge_y.to_mm
    z_mm = z.to_mm
    tr = caisson.transformation *
      Geom::Transformation.translation([150.mm, marge_y_mm.mm, z_mm.mm])
    entities.add_instance(defn, tr)

  end
  def self.placer_deco(entities, caisson, largeur_vide, z, ep, largeur_deco, marge_y)
    chemin = fichier(:deco)
    return UI.messagebox("Fichier manquant : deco") unless chemin

    name = File.basename(chemin, ".skp")
    defn = Sketchup.active_model.definitions[name]

    unless defn
      UI.messagebox("❌ Composant deco non préchargé : #{name}")
      return
    end

    ep_mm = ep.to_mm
    marge_y_mm = marge_y.to_mm
    z_mm = z.to_mm
    tr = caisson.transformation *
      Geom::Transformation.translation([largeur_vide-50.mm-largeur_deco, marge_y_mm.mm, z_mm.mm])
    entities.add_instance(defn, tr)

  end
  def self.placer_deco2(entities, caisson, largeur_vide, z, ep, largeur_deco, marge_y)
    chemin = fichier(:deco2)
    return UI.messagebox("Fichier manquant : deco2") unless chemin

    name = File.basename(chemin, ".skp")
    defn = Sketchup.active_model.definitions[name]

    unless defn
      UI.messagebox("❌ Composant deco2 non préchargé : #{name}")
      return
    end

    ep_mm = ep.to_mm
    marge_y_mm = marge_y.to_mm
    z_mm = z.to_mm
    tr = caisson.transformation *
      Geom::Transformation.translation([50.mm, marge_y_mm.mm, z_mm.mm])
    entities.add_instance(defn, tr)

  end
  def self.placer_verre_renverse(entities, caisson, largeur_vide, z, ep, largeur_verre_renverse, marge_y)
    chemin = fichier(:verre_renverse)
    return UI.messagebox("Fichier manquant : verre_renverse") unless chemin

    name = File.basename(chemin, ".skp")
    defn = Sketchup.active_model.definitions[name]

    unless defn
      UI.messagebox("❌ Verre renversé non préchargé : #{name}")
      return
    end


    # Conversion en mm pour le calcul
    largeur_vide_mm = largeur_vide.to_mm
    largeur_verre_renverse_mm = largeur_verre_renverse.to_mm
    ep_mm = ep.to_mm
    marge_y_mm = marge_y.to_mm
    z_mm = z.to_mm

    nb = (largeur_vide_mm / largeur_verre_renverse_mm).floor
    return if nb <= 0

    largeur_totale = nb * largeur_verre_renverse_mm
    x_depart = (largeur_vide_mm - largeur_totale) / 2 + ep_mm

    puts "🔹 largeur_vide = #{largeur_vide_mm} mm, largeur_verre_renverse = #{largeur_verre_renverse_mm} mm"
    puts "🔹 Nombre de verre renverse pouvant tenir: #{nb}"
    puts "🔹 largeur_totale = #{largeur_totale} mm, x_depart = #{x_depart} mm"

    nb.times do |i|
      x_mm = x_depart + i * largeur_verre_renverse_mm
      puts "→ i=#{i}, x_mm=#{x_mm}, z_mm=#{z_mm}, ep_mm=#{ep_mm}, marge_y_mm=#{marge_y_mm}"

      tr = caisson.transformation *
        Geom::Transformation.translation([x_mm.mm, marge_y_mm.mm+282.mm, z_mm.mm])
      entities.add_instance(defn, tr)
    end
    puts "✅ Placement des verre renversé terminé pour ce volume à z=#{z_mm} mm"
  end

  def self.placer_verres_et_assiettes(caisson, nb_etageres)
    return if nb_etageres <= 0

    ep = 18.mm
    largeur_verre    = 85.mm
    largeur_assiette = 130.mm
    marge_y_verre    = 20.mm   # distance devant la façade
    marge_y_assiette = 20.mm

    dims = dims_caisson(caisson)
    l = caisson.get_attribute("CAISSON", "largeur", 600.mm)
    h = caisson.get_attribute("CAISSON", "hauteur", 720.mm)
    puts "Dimensions caisson → Largeur: #{l} mm, Hauteur: #{h} mm"
    largeur_vide = l - 2 * ep

    # Hauteur intérieure sans socle et toit
    hauteur_int = h - 2 * ep
    hauteur_etageres = nb_etageres * ep
    hauteur_libre = hauteur_int - hauteur_etageres
    return if hauteur_libre <= 0

    # Hauteur libre entre étagères
    vide_entre_etagere = hauteur_libre / (nb_etageres + 1)

    grp = groupe_electromenager
    ents = grp.entities
    nbre_position_z=nb_etageres+1

    nbre_position_z.times do |i|
      # z de base du volume (au-dessus du socle + volumes précédents)
      z_base = ep + i * (ep + vide_entre_etagere)

      if i.even?
        placer_verres_dans_volume(ents, caisson, largeur_vide, z_base, ep, largeur_verre, marge_y_verre)
      else
        placer_assiettes_dans_volume(ents, caisson, largeur_vide, z_base, ep, largeur_assiette, marge_y_assiette)
      end

    end
  end

  def self.placer_verres_dans_volume(entities, caisson, largeur_vide, z, ep, largeur_verre, marge_y)
    chemin = fichier(:verre)
    return UI.messagebox("Fichier manquant : verre") unless chemin

    name = File.basename(chemin, ".skp")
    defn = Sketchup.active_model.definitions[name]

    unless defn
      UI.messagebox("❌ Verre non préchargé : #{name}")
      return
    end


    # Conversion en mm pour le calcul
    largeur_vide_mm = largeur_vide.to_mm
    largeur_verre_mm = largeur_verre.to_mm
    ep_mm = ep.to_mm
    marge_y_mm = marge_y.to_mm
    z_mm = z.to_mm

    nb = (largeur_vide_mm / largeur_verre_mm).floor
    return if nb <= 0

    largeur_totale = nb * largeur_verre_mm
    x_depart = (largeur_vide_mm - largeur_totale) / 2 + ep_mm

    puts "🔹 largeur_vide = #{largeur_vide_mm} mm, largeur_verre = #{largeur_verre_mm} mm"
    puts "🔹 Nombre de verres pouvant tenir: #{nb}"
    puts "🔹 largeur_totale = #{largeur_totale} mm, x_depart = #{x_depart} mm"

    nb.times do |i|
      x_mm = x_depart + i * largeur_verre_mm
      puts "→ i=#{i}, x_mm=#{x_mm}, z_mm=#{z_mm}, ep_mm=#{ep_mm}, marge_y_mm=#{marge_y_mm}"

      tr = caisson.transformation *
        Geom::Transformation.translation([x_mm.mm, marge_y_mm.mm, z_mm.mm])
      entities.add_instance(defn, tr)
    end
    puts "✅ Placement des verres terminé pour ce volume à z=#{z_mm} mm"
  end
  def self.placer_assiettes_dans_volume(entities, caisson, largeur_vide, z, ep, largeur_assiette, marge_y)
    chemin = fichier(:assiette)
    return UI.messagebox("Fichier manquant : assiette") unless chemin

    name = File.basename(chemin, ".skp")
    defn = Sketchup.active_model.definitions[name]

    unless defn
      UI.messagebox("❌ Assiette non préchargée : #{name}")
      return
    end


    # Conversion en mm pour le calcul
    largeur_vide_mm = largeur_vide.to_mm
    largeur_assiette_mm = largeur_assiette.to_mm
    ep_mm = ep.to_mm
    marge_y_mm = marge_y.to_mm
    z_mm = z.to_mm

    nb = (largeur_vide_mm / largeur_assiette_mm).floor
    return if nb <= 0

    largeur_totale = nb * largeur_assiette_mm
    x_depart = (largeur_vide_mm - largeur_totale) / 2 + ep_mm

    puts "🔹 largeur_vide = #{largeur_vide_mm} mm, largeur_assiette = #{largeur_assiette_mm} mm"
    puts "🔹 Nombre d'assiettes pouvant tenir: #{nb}"
    puts "🔹 largeur_totale = #{largeur_totale} mm, x_depart = #{x_depart} mm"

    nb.times do |i|
      x_mm = x_depart + i * largeur_assiette_mm
      puts "→ i=#{i}, x_mm=#{x_mm}, z_mm=#{z_mm}, ep_mm=#{ep_mm}, marge_y_mm=#{marge_y_mm}"

      tr = caisson.transformation *
        Geom::Transformation.translation([x_mm.mm, marge_y_mm.mm, z_mm.mm])
      entities.add_instance(defn, tr)
    end
    puts "✅ Placement des assiettes terminé pour ce volume à z=#{z_mm} mm"
  end

  # =====================================================
  # ♻️ REMPLACER CAISSON (LV / LL)
  # =====================================================
  def self.remplacer_caisson(caisson, type)
    grp = groupe_electromenager
    tr  = caisson.transformation
    caisson.erase!
    importer_direct(grp.entities, tr, type)
  end

  # =====================================================
  # 📦 IMPORT STANDARD
  # =====================================================
  def self.importer(caisson, type)
    grp = groupe_electromenager
    importer_direct(grp.entities, caisson.transformation, type, caisson)
  end

  # =====================================================
  # 📐 IMPORT BAS NIVEAU
  # =====================================================
  def self.importer_direct(entities, tr_parent, type, caisson=nil)
    model = Sketchup.active_model

    chemin = fichier(type)
    return UI.messagebox("Fichier manquant : #{type}") unless chemin

    # 🔹 Récupération de la définition déjà chargée
    name = File.basename(chemin, ".skp")
    defn = model.definitions[name]

    unless defn
      UI.messagebox("❌ Composant non préchargé : #{name}")
      return
    end

    # 🔹 Position locale
    x, y, z = position_locale(caisson, type)
    tr_local = Geom::Transformation.translation([x, y, z])

    # 🔹 Transformation finale (parent + local)
    tr_final = tr_parent * tr_local

    inst = entities.add_instance(defn, tr_final)
    inst.name = "Electro_#{type}_#{style_actuel}"
    inst
  end


  # =====================================================
  # 📐 DIMENSIONS CAISSON (ROTATION SAFE)
  # =====================================================
  def self.dims_caisson(caisson)
    bb = caisson.local_bounds
    { l: bb.width, p: bb.depth, h: bb.height }
  end

  # =====================================================
  # 📍 POSITION LOGIQUE
  # =====================================================
  def self.position_locale(caisson, type)
    # Dimensions du caisson
    dims = caisson ? dims_caisson(caisson) : { l: 600.mm, p: 600.mm, h: 720.mm }
    l = dims[:l]
    p = dims[:p]
    decalage_x = 0
    decalage_y = 0
    decalage_z = 0

    style = $CUISINE_STYLE || :rustique

    case style
    when :moderne
      decalage_x = 105.mm
      decalage_y = 15.mm
      decalage_z = 7.mm
    when :rustique
      decalage_x = 0.mm
      decalage_y = 0.mm
      decalage_z = 0
    end
    case type
    when :evier
      # centrage selon style
      [(l - 686.mm)/2,(570.mm - 400.mm)/2-decalage_y,761.mm+decalage_z]
    when :lv, :ll
      [(l - 610.mm)/2, 0.mm, -150.mm]
    when :plaque_900
      [(l - 900.mm)/2, 0.mm, 760.mm]
    when :plaque_600
      [(l - 678.mm)/2, 0.mm, 760.mm]
    when :vase
      [(l - 560.mm)/2, -100.mm, 760.mm]
    when :deco3
      [(l - 620.mm)/2,p-480.mm, 760.mm]
    when :four
      [(l - 595.mm)/2, -16.mm, 720.mm]
    when :four_mo
      [(l - 595.mm)/2, -16.mm, 720.mm]
    when :four_bas
      [(l - 595.mm)/2, -16.mm, 120.mm]
    when :ref_900
      [(l - 900.mm)/2, 0.mm, -1860.mm]
    when :ref_800
      [(l - 800.mm)/2, 0.mm, -1860.mm]
    when :ref_700
      [(l - 700.mm)/2, 0.mm, -1860.mm]
    when :ref_600
      [(l - 600.mm)/2, 0.mm, -1860.mm]
    when :hotte_900
      [(l - 900.mm)/2, -18.mm, -90.mm]
    when :hotte_600
      [(l - 600.mm)/2, -18.mm, -90.mm]
    when :hotte_deco_900
      [175.mm+(l - 900.mm)/2, -18.mm, 150.mm]
    when :hotte_deco_600
      [25.mm+(l - 600.mm)/2, -18.mm, 150.mm]
    else
      [0,0,0]
    end
  end

  # =====================================================
  # 👁️ placer lustre
  # =====================================================
  def self.placer_lustre
    model = Sketchup.active_model
    grp   = groupe_electromenager

    # Vérifie que $piece_data est défini
    unless $piece_data && $piece_data[:largeur] && $piece_data[:profondeur] && $piece_data[:hauteur]
      UI.messagebox("⚠️ Les dimensions de la pièce ne sont pas définies.")
      return
    end

    # Dimensions de la pièce en mm
    largeur   = $piece_data[:largeur].to_mm
    profondeur = $piece_data[:profondeur].to_mm
    hauteur   = $piece_data[:hauteur].to_mm

    style = style_actuel

    # Chemin du fichier Lustre selon style
    chemin = fichier(:lustre)
    return UI.messagebox("Fichier manquant : lustre") unless chemin

    name = File.basename(chemin, ".skp")
    defn = model.definitions[name]

    unless defn
      UI.messagebox("❌ Lustre non préchargé : #{name}")
      return
    end


    # Position centrale en mm
    x_mm = largeur / 2.0
    y_mm = (profondeur / 2.0)
    z_mm = hauteur  # 50 mm sous le plafond

    # Transformation pour SketchUp => en pouces
    tr = Geom::Transformation.translation([x_mm.mm, -y_mm.mm+620.mm, z_mm.mm])
    inst = grp.entities.add_instance(defn, tr)
    inst.name = "Lustre_#{style}"

    puts "✅ Lustre placé : #{style} à [#{x_mm}, #{y_mm}, #{z_mm}] "
    inst
  end
  def self.placer_vase
    sel = Sketchup.active_model.selection
    if sel.empty?
      UI.messagebox("Sélectionne un caisson bas")
      return
    end
    caisson = sel.first
    importer(caisson, :vase)

  end


  # =====================================================
  # 👁️ AFFICHER / CACHER
  # =====================================================
  def self.toggle_visibilite
    model = Sketchup.active_model
    # Tous les groupes nommés "Electro_*" ou le groupe global
    all_groups = model.entities.grep(Sketchup::Group).select { |g|
      g.name.start_with?("Electro_") || g.name == "ELECTROMENAGER"
    }

    # Si aucun trouvé
    if all_groups.empty?
      UI.messagebox("⚠️ Aucun électroménager trouvé à afficher/cacher")
      return
    end

    # Inverser l'état actuel (on prend le premier comme référence)
    new_state = !all_groups.first.hidden
    all_groups.each { |g| g.hidden = new_state }
  end

  # =========================
  # 🔹 Méthode pour précharger tous les SKP
  # =========================
  def self.precharger
    model = Sketchup.active_model
    return unless model
    defs = model.definitions

    puts "⏳ Préchargement des électroménagers en mémoire..."

    FILES.each_value do |style_hash|
      style_hash.each do |nom, fichier|
        path = File.join(BASE, fichier)

        if File.exist?(path)
          name = File.basename(fichier, ".skp")
          if defs[name]
            puts "ℹ️ #{fichier} déjà chargé."
          else
            begin
              defs.load(path) # <-- compatible SketchUp 2021
              puts "✅ #{fichier} chargé."
            rescue => e
              puts "⚠️ Impossible de charger #{fichier} : #{e.message}"
            end
          end
        else
          puts "⚠️ Fichier introuvable : #{fichier} (#{path})"
        end
      end
    end

    puts "✅ Tous les électroménagers sont préchargés !"
  end



end



model = Sketchup.active_model
@caisson_observer ||= CuisineBuilder::CaissonSelectionObserver.new
model.selection.add_observer(@caisson_observer)


# 🔹 Charger et reconstruire toutes les valeurs
CuisineBuilder.load_cuisine_memory
# 🔹 Les variables globales sont déjà mises à jour
puts "$piece_data : #{$piece_data.inspect}"
puts "$CUISINE_STYLE : #{$CUISINE_STYLE.inspect}"
puts "$CUISINE_POIGNEE : #{$CUISINE_POIGNEE.inspect}"
puts "$angle_ilot : #{$angle_ilot.inspect}"
puts "$deuxieme_etage : #{$deuxieme_etage.inspect}"
CuisineBuilder.creer_toolbar


#ElectromenagerBuilder.traiter_tous_les_caissons
#ElectromenagerBuilder.placer_plaque_sur_selection
