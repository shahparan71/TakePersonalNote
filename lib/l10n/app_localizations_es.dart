// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get archive => 'Archivo';

  @override
  String get noArchivedNotes => 'No hay notas archivadas';

  @override
  String get archiveInstruction =>
      'Mantén presionada una nota y archívala desde Notas';

  @override
  String get untitled => 'Sin título';

  @override
  String get restore => 'Restaurar';

  @override
  String get calendar => 'Calendario';

  @override
  String get noTasksForThisDay => 'No hay tareas para este día';

  @override
  String get dashboard => 'Panel';

  @override
  String get goodMorning => 'Buenos Días';

  @override
  String get goodAfternoon => 'Buenas Tardes';

  @override
  String get goodEvening => 'Buenas Noches';

  @override
  String get takeNotes => 'Tomar Notas';

  @override
  String get overview => 'Visión General';

  @override
  String get notesTitle => 'Notas';

  @override
  String get pending => 'Pendiente';

  @override
  String get pinned => 'Fijado';

  @override
  String get done => 'Hecho';

  @override
  String get upcomingTasks => 'Próximas Tareas';

  @override
  String get seeAll => 'Ver todo';

  @override
  String get noNotesOrTasksYet => 'No hay notas ni tareas aún';

  @override
  String get emptyWorkspaceRestore =>
      'Tu espacio de trabajo está vacío. Restaura una copia de seguridad previa de Google Drive para recuperar tus notas.';

  @override
  String get fetching => 'Obteniendo...';

  @override
  String get fetchFromGoogleDrive => 'Obtener de Google Drive';

  @override
  String get driveSyncActive => 'Sincronización Activa';

  @override
  String get driveSyncActiveDesc =>
      'Has iniciado sesión. Todos los datos se sincronizan automáticamente con Google Drive en tiempo real.';

  @override
  String get localDataReady => 'Sincronizar datos con Google Drive';

  @override
  String get saveLocalNotesDesc =>
      'Conéctate a Google Drive para combinar tus notas y tareas locales con tu copia en la nube sin perder ningún dato.';

  @override
  String get uploading => 'Sincronizando...';

  @override
  String get saveToGoogleDrive => 'Sincronizar con Google Drive';

  @override
  String get noUpcomingReminders => 'No hay recordatorios próximos';

  @override
  String get hiddenNotes => 'Notas Ocultas';

  @override
  String get noHiddenNotes => 'No hay notas ocultas';

  @override
  String get hiddenNotesDesc =>
      'Las notas que ocultas de la lista principal aparecen aquí. No se eliminan.';

  @override
  String get unhide => 'Mostrar';

  @override
  String get appLocked => 'Aplicación Bloqueada';

  @override
  String get pleaseAuthenticateToContinue => 'Autentícate para continuar';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get addTitle => 'Agregar Título';

  @override
  String get startTypingNote => 'Empieza a escribir tu nota aquí...';

  @override
  String get noteReminder => 'Recordatorio de Nota';

  @override
  String get expired => 'Caducado';

  @override
  String get repeat => 'Repetir';

  @override
  String get daily => 'Diariamente';

  @override
  String get weekly => 'Semanalmente';

  @override
  String get monthly => 'Mensualmente';

  @override
  String get custom => 'Personalizado';

  @override
  String get none => 'Ninguno';

  @override
  String get searchNotes => 'Buscar notas...';

  @override
  String get noNotesYet => 'No hay notas aún. ¡Agrega una!';

  @override
  String get noNotesInFolder => 'No hay notas en esta carpeta';

  @override
  String get hiddenNotesTooltip => 'Notas ocultas';

  @override
  String get cardViewTooltip => 'Vista de tarjeta';

  @override
  String get listViewTooltip => 'Vista de lista';

  @override
  String get sortTooltip => 'Ordenar';

  @override
  String get all => 'Todo';

  @override
  String get folder => 'Carpeta';

  @override
  String get noFolder => 'Sin carpeta';

  @override
  String get addFolder => 'Agregar carpeta';

  @override
  String get newFolder => 'Nuevo';

  @override
  String get newFolderTitle => 'Nueva Carpeta';

  @override
  String get folderNameHint => 'Nombre de carpeta';

  @override
  String get editFolder => 'Editar carpeta';

  @override
  String get editFolderTitle => 'Editar carpeta';

  @override
  String get deleteFolder => 'Eliminar carpeta';

  @override
  String get deleteFolderTitle => '¿Eliminar carpeta?';

  @override
  String deleteFolderConfirmation(String folderName) {
    return '¿Eliminar \"$folderName\"? Las notas de esta carpeta se moverán a Todo.';
  }

  @override
  String get folderAlreadyExists => 'Ya existe una carpeta con ese nombre.';

  @override
  String get folderUpdateFailed =>
      'No se pudo actualizar la carpeta. Inténtalo de nuevo.';

  @override
  String get folderCreated => 'Carpeta creada';

  @override
  String get folderDeleted => 'Carpeta eliminada';

  @override
  String get checklistMode => 'Modo lista de verificación';

  @override
  String get save => 'Guardar';

  @override
  String get create => 'Crear';

  @override
  String get moveToFolder => 'Mover a la carpeta';

  @override
  String get removeFromFolder => 'Eliminar de la carpeta';

  @override
  String get deleteNotesTitle => '¿Eliminar notas?';

  @override
  String get sortByDate => 'Ordenar por Fecha';

  @override
  String get sortByTitle => 'Ordenar por Título';

  @override
  String get sortByColor => 'Ordenar por Color';

  @override
  String get move => 'Mover';

  @override
  String get pin => 'Fijar';

  @override
  String get hide => 'Ocultar';

  @override
  String get delete => 'Eliminar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get settings => 'Configuración';

  @override
  String get general => 'General';

  @override
  String get appLanguage => 'Idioma de la App';

  @override
  String get appearance => 'Apariencia';

  @override
  String get themeMode => 'Modo de Tema';

  @override
  String get system => 'Sistema';

  @override
  String get light => 'Claro';

  @override
  String get dark => 'Oscuro';

  @override
  String get security => 'Seguridad';

  @override
  String get appLock => 'Bloqueo de App';

  @override
  String get appLockDesc => 'Requiere autenticación para abrir';

  @override
  String get batteryOptimization => 'Optimización de Batería';

  @override
  String get batteryOptimizationDesc => 'Desactiva para recordatorios fiables';

  @override
  String get storageBackup => 'Almacenamiento y Copia';

  @override
  String get syncDrive => 'Sincronizar con Google Drive';

  @override
  String get working => 'Trabajando...';

  @override
  String get tapToBackup => 'Toca para copiar o restaurar';

  @override
  String get autoSyncDrive => 'Autosincronizar con Google Drive';

  @override
  String get autoSyncDriveDesc =>
      'Hace copia automáticamente (requiere sesión)';

  @override
  String get exportData => 'Exportar Datos';

  @override
  String get googleDriveBackup => 'Copia en Google Drive';

  @override
  String get syncToDrive => 'Sincronizar a Drive';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get chooseExportFormat => 'Elige el formato de exportación:';

  @override
  String get tasks => 'Tareas';

  @override
  String get searchTasks => 'Buscar tareas...';

  @override
  String get deleteSelected => 'Eliminar selección';

  @override
  String get filter => 'Filtrar';

  @override
  String get noTasksYet => 'No hay tareas aún';

  @override
  String get completed => 'Completado';

  @override
  String get filterByPriority => 'Filtrar por Prioridad';

  @override
  String get filterByStatus => 'Filtrar por Estado';

  @override
  String get clearFilters => 'Borrar Filtros';

  @override
  String get deleteTask => 'Eliminar Tarea';

  @override
  String get newTask => 'Nueva Tarea';

  @override
  String get editTask => 'Editar Tarea';

  @override
  String get whatNeedsToBeDone => '¿Qué hay que hacer?';

  @override
  String get reliableReminders => 'Recordatorios Fiables';

  @override
  String get reliableRemindersDesc =>
      'Para asegurar que las notificaciones suenen a tiempo, desactiva la optimización de batería.';

  @override
  String get later => 'LUEGO';

  @override
  String get openSettings => 'CONFIGURACIÓN';

  @override
  String get taskReminder => 'Recordatorio de Tarea';

  @override
  String get customRepeat => 'Repetición Personalizada';

  @override
  String get every => 'Cada ';

  @override
  String get days => 'Días';

  @override
  String get weeks => 'Semanas';

  @override
  String get months => 'Meses';

  @override
  String get trash => 'Papelera';

  @override
  String get trashIsEmpty => 'La papelera está vacía';

  @override
  String get trashIsEmptyDesc =>
      'Las notas eliminadas aparecen aquí para que puedas restaurarlas o eliminarlas permanentemente.';

  @override
  String get trashAutoDeleteNotice =>
      'Las notas en la papelera se eliminan permanentemente después de 30 días. Toca una nota para verla.';

  @override
  String trashItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos en la papelera',
      one: '1 elemento en la papelera',
    );
    return '$_temp0';
  }

  @override
  String get clearAll => 'Vaciar';

  @override
  String get emptyTrashTitle => '¿Vaciar la papelera?';

  @override
  String emptyTrashConfirmation(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notas',
      one: '1 nota',
    );
    return '¿Eliminar permanentemente $_temp0? Esta acción no se puede deshacer.';
  }

  @override
  String get deleteForever => 'Eliminar para siempre';

  @override
  String get deleteForeverTitle => '¿Eliminar permanentemente?';

  @override
  String get deleteForeverConfirmation =>
      'Esta nota se eliminará permanentemente y no se podrá restaurar.';

  @override
  String get noteRestored => 'Nota restaurada';

  @override
  String get trashCleared => 'Papelera vaciada';

  @override
  String get trashClearedAndSynced =>
      'Papelera vaciada y copia en Google Drive actualizada';

  @override
  String get trashClearedDriveSyncFailed =>
      'Papelera vaciada localmente. No se pudo actualizar la copia en Google Drive.';

  @override
  String get emptyNotePreview => 'Sin contenido';

  @override
  String deletedLabel(String date) {
    return 'Eliminada $date';
  }

  @override
  String get newShareReceived => 'Nuevo Compartido Recibido';

  @override
  String get saveTextAsNoteOrTask =>
      '¿Quieres guardar este texto como Nota o Tarea?';

  @override
  String get asNote => 'COMO NOTA';

  @override
  String get asTask => 'COMO TAREA';

  @override
  String get supportSection => 'Apoyo';

  @override
  String get supportMyWork => 'Apoya mi trabajo';

  @override
  String get supportMyWorkDesc =>
      'Invítame un café para apoyar futuras actualizaciones';

  @override
  String get supportLinkNotConfigured =>
      'El enlace de apoyo aún no está configurado.';

  @override
  String get supportLinkOpenFailed =>
      'No se pudo abrir la página de apoyo. Inténtalo de nuevo.';

  @override
  String get noteAdded => 'Nota agregada';

  @override
  String get noteUpdated => 'Nota actualizada';

  @override
  String get notesUpdated => 'Notas actualizadas';

  @override
  String get taskAdded => 'Tarea agregada';

  @override
  String get taskUpdated => 'Tarea actualizada';

  @override
  String get noteDeleted => 'Nota eliminada';

  @override
  String get notesDeleted => 'Notas eliminadas';

  @override
  String get taskDeleted => 'Tarea eliminada';

  @override
  String get tasksDeleted => 'Tareas eliminadas';
}
