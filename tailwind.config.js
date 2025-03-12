module.exports = {
  content: [
    './app/views/**/*.html.{erb, slim}',
    './app/helpers/**/*.rb',
    './app/javascript/**/*.{js, jsx, vue}'],
  theme: {
    extend: {}
  },
  plugins: [
    require('@tailwindcss/forms'),
    require('@tailwindcss/typography'),
    require('daisyui')
  ]
};
