Srvivr is a social networking website that incorporates elements from media sources. It's design goals were to learn how to write and test a themed website, and to optimize its performance and make it scalable.

Written by Bo Lopker, Christopher Hall, Ian Whitfield, Ken O. Grønnbeck, Severin Sverdvik, Steven Bluen, and Xun Tang.

My contributions were in the users, friend adding, sessions, site security filters, and initial seeds for demonstrations.

## Running locally

Srvivr is a Rails 3.1 application that requires legacy Ruby, Node.js, and MySQL versions. Use Docker Desktop with Docker Compose so you do not need to install these runtimes separately on your computer. These end-of-life dependencies are for local development only; do not expose this setup to the public internet.

The Compose file has `dev` and `prod` profiles. Choose one profile at a time; both use ports 3000 and 3001.

```console
docker compose --profile dev up --build
```

The development profile creates and migrates `srvivr_dev`, then imports `db/locations_seed.sql` and runs `db/pythonseeds.py` before starting the heatmap and Rails services. The seed data is added only when the corresponding tables are empty, so restarting the profile does not erase development work. The generated demo accounts are `user1` through `user1000`, each with password `password`.

The development environment caches application classes and templates for faster requests in Docker. Restart the web service after changing Ruby or view files.

The app includes a compatibility initializer for Rails 3.1's MySQL primary-key definition. The map uses Leaflet with OpenStreetMap tiles and the seeded database-backed heatmap served on `localhost:3001`. The heatmap is enabled by default and can be toggled from the map's layer selector. Walking directions are requested from the public `routing.openstreetmap.de` service, which receives the start and destination coordinates.

The `prod` profile uses an external MySQL database and does not load development seeds. Set `PROD_DB_HOST`, `PROD_DB_NAME` (defaults to `srvivr`), `PROD_DB_USER`, and `PROD_DB_PASSWORD` in the environment. Create the production database first, then run migrations and start the app:

```console
docker compose --profile prod run --rm --no-deps web-prod bundle exec rake db:migrate
docker compose --profile prod up --build
```

The production container compiles assets before starting Rails. This profile provides the Rails production environment; it is not a hardened public deployment configuration.

Open `http://localhost:3000` in a browser. Press Ctrl+C to stop the app, then run `docker compose --profile dev down` or `docker compose --profile prod down`. The development database is kept in a Docker volume; to delete it and start fresh, run `docker compose --profile dev down -v`.

If the development web or seed service exits, inspect its error with `docker compose --profile dev logs web seed`.

The website initializes to look like these pictures:

![Home Screen](images/homescreen.png)
![Users](images/users.png)
![Map](images/map.png)
