(function () {
  var language = null;
  function selectLanguage(tag) {
    if (language || !tag) return;
    var code = tag.toLowerCase();
    if (code === 'ru' || code.indexOf('ru-') === 0) language = 'ru';
    if (code === 'en' || code.indexOf('en-') === 0) language = 'en';
  }

  selectLanguage(localStorage.getItem('language'));
  var browserLanguages = navigator.languages && navigator.languages.length ? navigator.languages : [navigator.language];
  for (var index = 0; index < browserLanguages.length; index++) selectLanguage(browserLanguages[index]);
  language = language || 'en';

  var storedTheme = localStorage.getItem('theme');
  var theme = ['light', 'dark', 'system', 'bootstrap'].indexOf(storedTheme) >= 0 ? storedTheme : 'light';
  window.location.replace(
    window.location.protocol + '//' + window.location.hostname + ':28080/?language=' + language + '&theme=' + theme
  );
})();
