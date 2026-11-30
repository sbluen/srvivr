FROM node:8.17.0-stretch-slim AS node

FROM corgibytes/ruby-1.9.3:1.0.1

WORKDIR /srvivr

COPY --from=node /usr/local/bin/node /usr/local/bin/node
RUN node --version

COPY Gemfile Gemfile.lock ./
RUN bundle _1.17.3_ install

COPY . .

EXPOSE 3000

CMD ["bundle", "exec", "rails", "server", "-b", "0.0.0.0"]
