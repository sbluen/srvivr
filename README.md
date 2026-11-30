Srvivr is a social networking website that incorporates elements from media sources. It's design goals were to learn how to write and test a themed website, and to optimize its performance and make it scalable.

Written by Bo Lopker, Christopher Hall, Ian Whitfield, Ken O. Grønnbeck, Severin Sverdvik, Steven Bluen, and Xun Tang.

My contributions were in the users, friend adding, sessions, site security filters, and initial seeds for demonstrations.

## Running locally

Srvivr is a Rails 3.1 application that requires legacy Ruby, Node.js, and MySQL versions. Use Docker Desktop with Docker Compose so you do not need to install these runtimes separately on your computer. These end-of-life dependencies are for local development only; do not expose this setup to the public internet.

From the project root, build the app image and start the database:

```console
docker compose build
docker compose up -d db
```

Create and migrate the development database:

```console
docker compose run --rm web bundle exec rake db:create db:migrate
```

The app includes a compatibility initializer for Rails 3.1's MySQL primary-key definition.

Start the app:

```console
docker compose up
```

Open `http://localhost:3000` in a browser. Press Ctrl+C to stop the app, then run `docker compose down` to stop the containers. The database is kept in a Docker volume; to delete it and start fresh, run `docker compose down -v`.

If the web container exits, inspect its error with `docker compose logs web`.

The demo-data seed script is not part of this setup; it relies on a legacy MySQL server-side file import.

The website initializes to look like these pictures:

![Home Screen](images/homescreen.png)
![Users](images/users.png)
![Map](images/map.png)
