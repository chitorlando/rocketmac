# Contribuir a RocketMac

[English below](#contributing-to-rocketmac)

Gracias por querer mejorar RocketMac. Esta guía explica cómo proponer un cambio y qué
se revisa antes de aceptarlo.

## Antes de empezar

- **¿Encontraste un error?** Abre un issue con la plantilla «Error».
- **¿Un fallo de seguridad?** No abras un issue público: sigue [SECURITY.md](SECURITY.md).
- **¿Una idea o un cambio grande?** Abre primero un issue con la plantilla «Idea» para
  comentarlo. Así nadie trabaja en algo que no encaja.
- Los issues marcados `good first issue` y `help wanted` están pensados para empezar.

## Preparar el entorno

Revisa los [requisitos](README.md#requisitos). Después haz un *fork* del repositorio y:

```bash
git clone https://github.com/<tu-usuario>/rocketmac.git
cd rocketmac
make test   # compila y ejecuta los tests
make run    # compila y lanza la app
```

No necesitas variables de entorno, archivo `.env`, claves ni certificado: la app se firma
en local sin identidad. Las claves de firma y de actualizaciones solo existen en la
publicación de versiones y nunca se comparten.

Si tu Mac no puede compilar el proyecto, la CI de tu pull request genera la app y puedes
descargarla para probarla (ver [Desarrollo](README.md#desarrollo)).

## Hacer el cambio

- **Una rama por cambio**, creada desde `main` actualizada.
- **Commits pequeños**, uno por cambio, con mensajes en inglés que digan qué cambia
  para quien usa la app o para el código, por ejemplo
  *«Keep the dismissal of the trash dialogs on the main actor»*.
- **Respeta la [arquitectura](README.md#arquitectura) y los
  [principios del código](README.md#principios-del-código)**: cada función depende solo de
  `RocketMacCore` y `RocketMacUI`, y las dependencias se inyectan con protocolos pequeños.
- **Tests para la lógica nueva**, con Swift Testing. Dentro de `#expect` y `#require`
  usa closures en lugar de key paths con `allSatisfy`, `contains(where:)`, `first(where:)`
  o `filter`: con key paths el compilador de la CI falla.
- **Textos en inglés y en español.** Sigue [Añadir y traducir textos](README.md#añadir-y-traducir-textos)
  y ejecuta `make strings`.
- **Seguridad primero.** Ningún cambio puede saltarse las reglas de
  [Seguridad primero](README.md#seguridad-primero): todo va a la Papelera, el usuario
  revisa antes de limpiar y la app no envía datos.
- **Sin dependencias nuevas** sin comentarlo antes en un issue.

## Abrir el pull request

- Ábrelo contra `main` y rellena la plantilla. Enlaza el issue con `Closes #123`.
- Deja marcada la opción **«Allow edits by maintainers»**.
- La CI no se ejecuta en un pull request externo hasta que la apruebe quien mantiene
  el proyecto. Después debe pasar «Build and test», y la rama debe estar al día con `main`.
- Si cambias la interfaz, añade capturas en modo claro y oscuro.

## Qué se revisa

- Que el cambio haga lo que promete, con tests y sin romper otras funciones.
- Que los textos estén en los dos idiomas y se entiendan sin saber de informática.
- Que respete Seguridad primero.
- **Los archivos delicados reciben una revisión más estricta**: `.github/workflows/`,
  `scripts/`, `Support/Info.plist` y `Package.swift`. Se ejecutan con los secretos de
  publicación o deciden de dónde llegan las actualizaciones, así que los cambios en ellos
  solo se aceptan si son imprescindibles.

Quien mantiene el proyecto fusiona los pull requests aprobados. Llegan a los usuarios
en la siguiente versión publicada.

## Licencia

Al contribuir aceptas que tu aportación se publique bajo la [licencia MIT](LICENSE)
del proyecto.

---

# Contributing to RocketMac

Thank you for wanting to improve RocketMac. This guide explains how to propose a change
and what is reviewed before it is accepted. The README is in Spanish; its sections are
linked below.

## Before you start

- **Found a bug?** Open an issue with the "Bug" template.
- **A security issue?** Don't open a public issue: follow [SECURITY.md](SECURITY.md).
- **An idea or a large change?** Open an issue with the "Idea" template first to discuss
  it, so nobody works on something that doesn't fit.
- Issues labeled `good first issue` and `help wanted` are good places to start.

## Set up

Check the [requirements](README.md#requisitos). Then fork the repository and:

```bash
git clone https://github.com/<your-username>/rocketmac.git
cd rocketmac
make test   # builds and runs the tests
make run    # builds and launches the app
```

You don't need environment variables, a `.env` file, keys or a certificate: the app is
signed locally without an identity. The signing and update keys are only used to publish
releases and are never shared.

If your Mac can't build the project, your pull request's CI builds the app and you can
download it to try it (see [Desarrollo](README.md#desarrollo)).

## Make the change

- **One branch per change**, created from an up-to-date `main`.
- **Small commits**, one per change, with English messages that say what changes for the
  people using the app or for the code, such as
  *"Keep the dismissal of the trash dialogs on the main actor"*.
- **Follow the [architecture](README.md#arquitectura) and the
  [code principles](README.md#principios-del-código)**: each feature depends only on
  `RocketMacCore` and `RocketMacUI`, and dependencies are injected through small protocols.
- **Tests for new logic**, with Swift Testing. Inside `#expect` and `#require`, use
  closures instead of key paths with `allSatisfy`, `contains(where:)`, `first(where:)` or
  `filter`: with key paths the CI compiler fails.
- **Text in English and Spanish.** Follow [Añadir y traducir textos](README.md#añadir-y-traducir-textos)
  and run `make strings`.
- **Safety first.** No change may bypass the rules in
  [Seguridad primero](README.md#seguridad-primero): everything goes to the Trash, people
  review before cleaning, and the app sends no data.
- **No new dependencies** without discussing them in an issue first.

## Open the pull request

- Open it against `main` and fill in the template. Link the issue with `Closes #123`.
- Keep **"Allow edits by maintainers"** checked.
- CI doesn't run on an outside pull request until the maintainer approves it. Then
  "Build and test" must pass, and the branch must be up to date with `main`.
- If you change the interface, add screenshots in light and dark mode.

## What is reviewed

- That the change does what it promises, with tests and without breaking other features.
- That the text is in both languages and is clear to people who aren't technical.
- That it follows Safety first.
- **Sensitive files get a stricter review**: `.github/workflows/`, `scripts/`,
  `Support/Info.plist` and `Package.swift`. They run with the release secrets or decide
  where updates come from, so changes to them are only accepted when they are essential.

The maintainer merges approved pull requests. They reach people in the next release.

## License

By contributing, you agree that your contribution is published under the project's
[MIT license](LICENSE).
