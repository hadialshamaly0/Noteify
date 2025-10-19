import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'app_title': 'Noteifey',
      'notes': 'Notes',
      'add_note': 'Add Note',
      'edit_note': 'Edit Note',
      'title': 'Title',
      'content': 'Content',
      'category': 'Category',
      'save': 'Save',
      'cancel': 'Cancel',
      'delete': 'Delete',
      'search': 'Search',
      'settings': 'Settings',
      'language': 'Language',
      'english': 'English',
      'arabic': 'Arabic',
      'theme': 'Theme',
      'dark_mode': 'Dark Mode',
      'light_mode': 'Light Mode',
      'all': 'All',
      'personal': 'Personal',
      'work': 'Work',
      'ideas': 'Ideas',
      'important': 'Important',
      'custom': 'Custom',
      'no_notes': 'No notes yet',
      'create_first_note': 'Create your first note',
      'delete_note': 'Delete Note',
      'delete_note_confirm': 'Are you sure you want to delete this note?',
      'yes': 'Yes',
      'no': 'No',
      'search_notes': 'Search notes...',
      'last_edited': 'Last edited',
      'created': 'Created',
      'add_image': 'Add Image',
      'select_category': 'Select category',
      'custom_category': 'Custom Category',
      'enter_category_name': 'Enter category name',
      'layout_style': 'Layout Style',
      'grid': 'Grid',
      'list': 'List',
      'compact': 'Compact',
      'masonry': 'Masonry',
      'select_language': 'Select Language',
      'app_settings': 'App Settings',
      'appearance': 'Appearance',
      'general': 'General',
      'about': 'About',
      'version': 'Version',
      'developer': 'Developer',
      'new_note': 'New Note',
      'note_title': 'Note Title',
      'note_content': 'Note Content',
      'start_writing': 'Start writing your note...',
      'note_details': 'Note Details',
      'attached_images': 'Attached Images',
      'images_attached': 'images attached',
      'untitled_note': 'Untitled Note',
      'could_not_load_image': 'Could not load image. Please try again.',
      'note_saved': 'Note saved',
      'delete_confirm': 'Are you sure you want to delete this note?',
      'reminders': 'Reminders',
      'travel': 'Travel',
      'shopping': 'Shopping',
      'health': 'Health',
      'finance': 'Finance',
      'add_new': 'Add New...',
      'enter_new_category': 'Enter new category name',
      'no_matches_found': 'No matches found',
      'no_notes_found': 'No notes found',
      'try_different_search': 'Try a different search term',
      'tap_plus_to_create': 'Tap the + button to create one',
      'my_notes': 'My Notes',
      'daily_notes': 'Daily Notes',
      'favorites': 'Favorites',
      'categories': 'Categories',
      'filter_by': 'Filter by',
      'sort_by': 'Sort by',
      'newest_first': 'Newest First',
      'oldest_first': 'Oldest First',
      'alphabetical': 'Alphabetical',
      'note_saved_title': 'Note Saved',
      'note_saved_message': 'Successfully saved to your collection',
      'choose_layout': 'Choose Layout',
      'grid_view': 'Grid View',
      'list_view': 'List View',
      'compact_view': 'Compact View',
      'masonry_view': 'Masonry View',
      'card_based_grid': 'Card-based grid layout',
      'full_width_list': 'Full-width list layout',
      'space_efficient': 'Space-efficient layout',
      'dynamic_tile': 'Dynamic tile sizing',
      'welcome_back': '✨ Welcome back',
      'ready_to_capture': 'Ready to capture your ideas ✨',
      'developer_info': 'Syrian programmer passionate about creating beautiful and functional applications',
    },
    'ar': {
      'app_title': 'نوتيفاي',
      'notes': 'الملاحظات',
      'add_note': 'إضافة ملاحظة',
      'edit_note': 'تعديل الملاحظة',
      'title': 'العنوان',
      'content': 'المحتوى',
      'category': 'التصنيف',
      'save': 'حفظ',
      'cancel': 'إلغاء',
      'delete': 'حذف',
      'search': 'بحث',
      'settings': 'الإعدادات',
      'language': 'اللغة',
      'english': 'الإنجليزية',
      'arabic': 'العربية',
      'theme': 'المظهر',
      'dark_mode': 'الوضع الليلي',
      'light_mode': 'الوضع النهاري',
      'all': 'الكل',
      'personal': 'شخصي',
      'work': 'عمل',
      'ideas': 'أفكار',
      'important': 'مهم',
      'custom': 'مخصص',
      'no_notes': 'لا توجد ملاحظات',
      'create_first_note': 'أنشئ أول ملاحظة لك',
      'delete_note': 'حذف الملاحظة',
      'delete_note_confirm': 'هل أنت متأكد من حذف هذه الملاحظة؟',
      'yes': 'نعم',
      'no': 'لا',
      'search_notes': 'البحث في الملاحظات...',
      'last_edited': 'آخر تعديل',
      'created': 'تم الإنشاء',
      'add_image': 'إضافة صورة',
      'select_category': 'اختر التصنيف',
      'custom_category': 'تصنيف مخصص',
      'enter_category_name': 'أدخل اسم التصنيف',
      'layout_style': 'نمط العرض',
      'grid': 'شبكة',
      'list': 'قائمة',
      'compact': 'مضغوط',
      'masonry': 'متداخل',
      'select_language': 'اختر اللغة',
      'app_settings': 'إعدادات التطبيق',
      'appearance': 'المظهر',
      'general': 'عام',
      'about': 'حول',
      'version': 'الإصدار',
      'developer': 'المطور',
      'new_note': 'ملاحظة جديدة',
      'note_title': 'عنوان الملاحظة',
      'note_content': 'محتوى الملاحظة',
      'start_writing': 'ابدأ كتابة ملاحظتك...',
      'note_details': 'تفاصيل الملاحظة',
      'attached_images': 'الصور المرفقة',
      'images_attached': 'صور مرفقة',
      'untitled_note': 'ملاحظة بدون عنوان',
      'could_not_load_image': 'تعذر تحميل الصورة. يرجى المحاولة مرة أخرى.',
      'note_saved': 'تم حفظ الملاحظة',
      'delete_confirm': 'هل أنت متأكد من حذف هذه الملاحظة؟',
      'reminders': 'تذكيرات',
      'travel': 'سفر',
      'shopping': 'تسوق',
      'health': 'صحة',
      'finance': 'مالية',
      'add_new': 'إضافة جديد...',
      'enter_new_category': 'أدخل اسم التصنيف الجديد',
      'no_matches_found': 'لا توجد نتائج مطابقة',
      'no_notes_found': 'لا توجد ملاحظات',
      'try_different_search': 'جرب كلمة بحث مختلفة',
      'tap_plus_to_create': 'اضغط على زر + لإنشاء ملاحظة',
      'my_notes': 'ملاحظاتي',
      'daily_notes': 'ملاحظات يومية',
      'favorites': 'المفضلة',
      'categories': 'التصنيفات',
      'filter_by': 'تصفية حسب',
      'sort_by': 'ترتيب حسب',
      'newest_first': 'الأحدث أولاً',
      'oldest_first': 'الأقدم أولاً',
      'alphabetical': 'أبجدياً',
      'note_saved_title': 'تم حفظ الملاحظة',
      'note_saved_message': 'تم الحفظ بنجاح في مجموعتك',
      'choose_layout': 'اختر التخطيط',
      'grid_view': 'عرض الشبكة',
      'list_view': 'عرض القائمة',
      'compact_view': 'العرض المضغوط',
      'masonry_view': 'عرض التداخل',
      'card_based_grid': 'تخطيط شبكة بالبطاقات',
      'full_width_list': 'تخطيط قائمة بعرض كامل',
      'space_efficient': 'تخطيط موفر للمساحة',
      'dynamic_tile': 'تغيير حجم البلاطات ديناميكياً',
      'welcome_back': '✨ أهلاً بعودتك',
      'ready_to_capture': 'مستعد لالتقاط أفكارك ✨',
      'developer_info': 'مبرمج سوري شغوف بصنع تطبيقات جميلة ووظيفية',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }

  // Getters for common translations
  String get appTitle => translate('app_title');
  String get notes => translate('notes');
  String get addNote => translate('add_note');
  String get editNote => translate('edit_note');
  String get title => translate('title');
  String get content => translate('content');
  String get category => translate('category');
  String get save => translate('save');
  String get cancel => translate('cancel');
  String get delete => translate('delete');
  String get search => translate('search');
  String get settings => translate('settings');
  String get language => translate('language');
  String get english => translate('english');
  String get arabic => translate('arabic');
  String get theme => translate('theme');
  String get darkMode => translate('dark_mode');
  String get lightMode => translate('light_mode');
  String get all => translate('all');
  String get personal => translate('personal');
  String get work => translate('work');
  String get ideas => translate('ideas');
  String get important => translate('important');
  String get custom => translate('custom');
  String get noNotes => translate('no_notes');
  String get createFirstNote => translate('create_first_note');
  String get deleteNote => translate('delete_note');
  String get deleteNoteConfirm => translate('delete_note_confirm');
  String get yes => translate('yes');
  String get no => translate('no');
  String get searchNotes => translate('search_notes');
  String get lastEdited => translate('last_edited');
  String get created => translate('created');
  String get addImage => translate('add_image');
  String get selectCategory => translate('select_category');
  String get customCategory => translate('custom_category');
  String get enterCategoryName => translate('enter_category_name');
  String get layoutStyle => translate('layout_style');
  String get grid => translate('grid');
  String get list => translate('list');
  String get compact => translate('compact');
  String get masonry => translate('masonry');
  String get selectLanguage => translate('select_language');
  String get appSettings => translate('app_settings');
  String get appearance => translate('appearance');
  String get general => translate('general');
  String get about => translate('about');
  String get version => translate('version');
  String get developer => translate('developer');
  String get newNote => translate('new_note');
  String get noteTitle => translate('note_title');
  String get noteContent => translate('note_content');
  String get startWriting => translate('start_writing');
  String get noteDetails => translate('note_details');
  String get attachedImages => translate('attached_images');
  String get imagesAttached => translate('images_attached');
  String get untitledNote => translate('untitled_note');
  String get couldNotLoadImage => translate('could_not_load_image');
  String get noteSaved => translate('note_saved');
  String get deleteConfirm => translate('delete_confirm');
  String get travel => translate('travel');
  String get shopping => translate('shopping');
  String get health => translate('health');
  String get finance => translate('finance');
  String get addNew => translate('add_new');
  String get reminders => translate('reminders');
  String get enterNewCategory => translate('enter_new_category');
  String get noMatchesFound => translate('no_matches_found');
  String get noNotesFound => translate('no_notes_found');
  String get tryDifferentSearch => translate('try_different_search');
  String get tapPlusToCreate => translate('tap_plus_to_create');
  String get myNotes => translate('my_notes');
  String get dailyNotes => translate('daily_notes');
  String get favorites => translate('favorites');
  String get categories => translate('categories');
  String get filterBy => translate('filter_by');
  String get sortBy => translate('sort_by');
  String get newestFirst => translate('newest_first');
  String get oldestFirst => translate('oldest_first');
  String get alphabetical => translate('alphabetical');
  String get noteSavedTitle => translate('note_saved_title');
  String get noteSavedMessage => translate('note_saved_message');
  String get chooseLayout => translate('choose_layout');
  String get gridView => translate('grid_view');
  String get listView => translate('list_view');
  String get compactView => translate('compact_view');
  String get masonryView => translate('masonry_view');
  String get cardBasedGrid => translate('card_based_grid');
  String get fullWidthList => translate('full_width_list');
  String get spaceEfficient => translate('space_efficient');
  String get dynamicTile => translate('dynamic_tile');
  String get welcomeBack => translate('welcome_back');
  String get readyToCapture => translate('ready_to_capture');
  String get developerInfo => translate('developer_info');
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'ar'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

