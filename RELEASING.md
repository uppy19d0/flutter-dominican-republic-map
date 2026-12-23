# Publicar en pub.dev

## Primera versión (manual, una sola vez)

pub.dev no permite crear un paquete nuevo desde GitHub Actions.

```sh
flutter pub get
flutter analyze
flutter test
flutter pub publish --dry-run
flutter pub publish
```

Después, en pub.dev → paquete → Admin → Automated publishing:

- Repositorio: `uppy19d0/flutter-dominican-republic-map`
- Tag pattern: `v{{version}}`

## Versiones siguientes

1. Cambia `version` en `pubspec.yaml` y añade la entrada en `CHANGELOG.md`.
2. Haz commit y espera a que CI esté en verde.
3. Crea y sube el tag: `git tag v1.5.1 && git push origin v1.5.1`.

`publish.yml` repite las pruebas y publica con OIDC, sin tokens guardados.
