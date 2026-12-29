// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get archive => 'Archive';

  @override
  String get noArchivedNotes => 'Aucune note archivée';

  @override
  String get archiveInstruction =>
      'Appuyez longuement sur une note et archivez-la depuis Notes';

  @override
  String get untitled => 'Sans titre';

  @override
  String get restore => 'Restaurer';

  @override
  String get calendar => 'Calendrier';

  @override
  String get noTasksForThisDay => 'Aucune tâche pour ce jour';

  @override
  String get dashboard => 'Tableau de bord';

  @override
  String get goodMorning => 'Bonjour';

  @override
  String get goodAfternoon => 'Bon après-midi';

  @override
  String get goodEvening => 'Bonsoir';

  @override
  String get takeNotes => 'Prendre des notes';

  @override
  String get overview => 'Aperçu';

  @override
  String get notesTitle => 'Notes';

  @override
  String get pending => 'En attente';

  @override
  String get pinned => 'Épinglé';

  @override
  String get done => 'Terminé';

  @override
  String get upcomingTasks => 'Tâches à venir';

  @override
  String get seeAll => 'Voir tout';

  @override
  String get noNotesOrTasksYet => 'Aucune note ou tâche pour le moment';

  @override
  String get emptyWorkspaceRestore =>
      'Votre espace de travail est vide. Restaurez une sauvegarde précédente depuis Google Drive pour récupérer vos notes.';

  @override
  String get fetching => 'Récupération...';

  @override
  String get fetchFromGoogleDrive => 'Récupérer de Google Drive';

  @override
  String get driveSyncActive => 'Synchronisation Drive active';

  @override
  String get driveSyncActiveDesc =>
      'Vous êtes connecté. Toutes les données sont automatiquement synchronisées sur Google Drive en temps réel.';

  @override
  String get localDataReady => 'Synchroniser les données avec Google Drive';

  @override
  String get saveLocalNotesDesc =>
      'Connectez-vous à Google Drive pour combiner vos notes et tâches locales avec votre sauvegarde cloud sans rien perdre.';

  @override
  String get uploading => 'Synchronisation...';

  @override
  String get saveToGoogleDrive => 'Synchroniser avec Google Drive';

  @override
  String get noUpcomingReminders => 'Aucun rappel à venir';

  @override
  String get hiddenNotes => 'Notes Masquées';

  @override
  String get noHiddenNotes => 'Aucune note masquée';

  @override
  String get hiddenNotesDesc =>
      'Les notes que vous masquez de la liste principale apparaissent ici. Elles ne sont pas supprimées.';

  @override
  String get unhide => 'Afficher';

  @override
  String get appLocked => 'Application Verrouillée';

  @override
  String get pleaseAuthenticateToContinue =>
      'Veuillez vous authentifier pour continuer';

  @override
  String get unlock => 'Déverrouiller';

  @override
  String get addTitle => 'Ajouter un titre';

  @override
  String get startTypingNote => 'Commencez à taper votre note ici...';

  @override
  String get noteReminder => 'Rappel de note';

  @override
  String get expired => 'Expiré';

  @override
  String get repeat => 'Répéter';

  @override
  String get daily => 'Quotidien';

  @override
  String get weekly => 'Hebdomadaire';

  @override
  String get monthly => 'Mensuel';

  @override
  String get custom => 'Personnalisé';

  @override
  String get none => 'Aucun';

  @override
  String get searchNotes => 'Rechercher des notes...';

  @override
  String get noNotesYet => 'Aucune note pour le moment. Ajoutez-en une !';

  @override
  String get noNotesInFolder => 'Aucune note dans ce dossier';

  @override
  String get hiddenNotesTooltip => 'Notes masquées';

  @override
  String get cardViewTooltip => 'Vue carte';

  @override
  String get listViewTooltip => 'Vue liste';

  @override
  String get sortTooltip => 'Trier';

  @override
  String get all => 'Tout';

  @override
  String get folder => 'Dossier';

  @override
  String get noFolder => 'Aucun dossier';

  @override
  String get addFolder => 'Ajouter un dossier';

  @override
  String get newFolder => 'Nouveau';

  @override
  String get newFolderTitle => 'Nouveau Dossier';

  @override
  String get folderNameHint => 'Nom du dossier';

  @override
  String get editFolder => 'Modifier le dossier';

  @override
  String get editFolderTitle => 'Modifier le dossier';

  @override
  String get deleteFolder => 'Supprimer le dossier';

  @override
  String get deleteFolderTitle => 'Supprimer le dossier ?';

  @override
  String deleteFolderConfirmation(String folderName) {
    return 'Supprimer \"$folderName\" ? Les notes de ce dossier seront déplacées vers Tout.';
  }

  @override
  String get folderAlreadyExists => 'Un dossier portant ce nom existe déjà.';

  @override
  String get folderUpdateFailed =>
      'Impossible de mettre à jour le dossier. Veuillez réessayer.';

  @override
  String get folderCreated => 'Dossier créé';

  @override
  String get folderDeleted => 'Dossier supprimé';

  @override
  String get checklistMode => 'Mode liste de contrôle';

  @override
  String get save => 'Enregistrer';

  @override
  String get create => 'Créer';

  @override
  String get moveToFolder => 'Déplacer vers le dossier';

  @override
  String get removeFromFolder => 'Retirer du dossier';

  @override
  String get deleteNotesTitle => 'Supprimer les notes ?';

  @override
  String get sortByDate => 'Trier par date';

  @override
  String get sortByTitle => 'Trier par titre';

  @override
  String get sortByColor => 'Trier par couleur';

  @override
  String get move => 'Déplacer';

  @override
  String get pin => 'Épingler';

  @override
  String get hide => 'Masquer';

  @override
  String get delete => 'Supprimer';

  @override
  String get cancel => 'Annuler';

  @override
  String get settings => 'Paramètres';

  @override
  String get general => 'Général';

  @override
  String get appLanguage => 'Langue de l\'app';

  @override
  String get appearance => 'Apparence';

  @override
  String get themeMode => 'Mode du thème';

  @override
  String get system => 'Système';

  @override
  String get light => 'Clair';

  @override
  String get dark => 'Sombre';

  @override
  String get security => 'Sécurité';

  @override
  String get appLock => 'Verrouillage de l\'app';

  @override
  String get appLockDesc => 'Nécessite une authentification';

  @override
  String get batteryOptimization => 'Optimisation de la batterie';

  @override
  String get batteryOptimizationDesc => 'Désactiver pour des rappels fiables';

  @override
  String get storageBackup => 'Stockage et sauvegarde';

  @override
  String get syncDrive => 'Synchroniser avec Google Drive';

  @override
  String get working => 'En cours...';

  @override
  String get tapToBackup => 'Appuyez pour sauvegarder ou restaurer';

  @override
  String get autoSyncDrive => 'Synchronisation auto Google Drive';

  @override
  String get autoSyncDriveDesc => 'Sauvegarde automatique (connexion requise)';

  @override
  String get exportData => 'Exporter les données';

  @override
  String get googleDriveBackup => 'Sauvegarde Google Drive';

  @override
  String get syncToDrive => 'Synchroniser sur Drive';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get chooseExportFormat => 'Choisissez le format d\'exportation :';

  @override
  String get tasks => 'Tâches';

  @override
  String get searchTasks => 'Rechercher des tâches...';

  @override
  String get deleteSelected => 'Supprimer la sélection';

  @override
  String get filter => 'Filtrer';

  @override
  String get noTasksYet => 'Aucune tâche pour le moment';

  @override
  String get completed => 'Terminé';

  @override
  String get filterByPriority => 'Filtrer par priorité';

  @override
  String get filterByStatus => 'Filtrer par statut';

  @override
  String get clearFilters => 'Effacer les filtres';

  @override
  String get deleteTask => 'Supprimer la tâche';

  @override
  String get newTask => 'Nouvelle tâche';

  @override
  String get editTask => 'Modifier la tâche';

  @override
  String get whatNeedsToBeDone => 'Que faut-il faire ?';

  @override
  String get reliableReminders => 'Rappels fiables';

  @override
  String get reliableRemindersDesc =>
      'Pour garantir que les rappels sonnent à l\'heure, désactivez l\'optimisation de la batterie.';

  @override
  String get later => 'PLUS TARD';

  @override
  String get openSettings => 'PARAMÈTRES';

  @override
  String get taskReminder => 'Rappel de tâche';

  @override
  String get customRepeat => 'Répétition personnalisée';

  @override
  String get every => 'Chaque ';

  @override
  String get days => 'Jours';

  @override
  String get weeks => 'Semaines';

  @override
  String get months => 'Mois';

  @override
  String get trash => 'Corbeille';

  @override
  String get trashIsEmpty => 'La corbeille est vide';

  @override
  String get trashIsEmptyDesc =>
      'Les notes supprimées apparaissent ici afin que vous puissiez les restaurer ou les supprimer définitivement.';

  @override
  String get trashAutoDeleteNotice =>
      'Les notes dans la corbeille sont supprimées définitivement après 30 jours. Appuyez sur une note pour l\'aperçu.';

  @override
  String trashItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments dans la corbeille',
      one: '1 élément dans la corbeille',
    );
    return '$_temp0';
  }

  @override
  String get clearAll => 'Tout vider';

  @override
  String get emptyTrashTitle => 'Vider la corbeille ?';

  @override
  String emptyTrashConfirmation(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '1 note',
    );
    return 'Supprimer définitivement $_temp0 ? Cette action est irréversible.';
  }

  @override
  String get deleteForever => 'Supprimer définitivement';

  @override
  String get deleteForeverTitle => 'Supprimer définitivement ?';

  @override
  String get deleteForeverConfirmation =>
      'Cette note sera supprimée définitivement et ne pourra pas être restaurée.';

  @override
  String get noteRestored => 'Note restaurée';

  @override
  String get trashCleared => 'Corbeille vidée';

  @override
  String get trashClearedAndSynced =>
      'Corbeille vidée et sauvegarde Google Drive mise à jour';

  @override
  String get trashClearedDriveSyncFailed =>
      'Corbeille vidée localement. Impossible de mettre à jour la sauvegarde Google Drive.';

  @override
  String get emptyNotePreview => 'Aucun contenu';

  @override
  String deletedLabel(String date) {
    return 'Supprimée $date';
  }

  @override
  String get newShareReceived => 'Nouveau partage reçu';

  @override
  String get saveTextAsNoteOrTask =>
      'Voulez-vous enregistrer ce texte comme note ou tâche ?';

  @override
  String get asNote => 'COMME NOTE';

  @override
  String get asTask => 'COMME TÂCHE';

  @override
  String get supportSection => 'Soutien';

  @override
  String get supportMyWork => 'Soutenir mon travail';

  @override
  String get supportMyWorkDesc =>
      'Offrez-moi un café pour soutenir les mises à jour';

  @override
  String get supportLinkNotConfigured =>
      'Le lien de soutien n\'est pas encore configuré.';

  @override
  String get supportLinkOpenFailed =>
      'Impossible d\'ouvrir la page de soutien. Veuillez réessayer.';

  @override
  String get noteAdded => 'Note ajoutée';

  @override
  String get noteUpdated => 'Note mise à jour';

  @override
  String get notesUpdated => 'Notes mises à jour';

  @override
  String get taskAdded => 'Tâche ajoutée';

  @override
  String get taskUpdated => 'Tâche mise à jour';

  @override
  String get noteDeleted => 'Note supprimée';

  @override
  String get notesDeleted => 'Notes supprimées';

  @override
  String get taskDeleted => 'Tâche supprimée';

  @override
  String get tasksDeleted => 'Tâches supprimées';
}
