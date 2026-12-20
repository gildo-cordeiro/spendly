alter table users
  add column mascot_character varchar(16),
  add column mascot_color varchar(7),
  add constraint users_mascot_complete check ((mascot_character is null) = (mascot_color is null)),
  add constraint users_mascot_character_known check (mascot_character in ('PENNY', 'MAX')),
  add constraint users_mascot_color_known check (
    mascot_color in ('#7058C8', '#A99AE8', '#5487CC', '#70C6A5', '#F4C56E', '#EF858C')
  );
