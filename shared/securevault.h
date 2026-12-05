#pragma once

#include <QObject>
#include <QString>

// Encrypted storage for city accounts, backed by what each platform offers:
// the Android Keystore, the iOS Keychain or Sailfish Secrets. Each has its own
// implementation file. core/store.js is the only user.
class SecureVault : public QObject
{
    Q_OBJECT

  public:
    using QObject::QObject;

    // "" if nothing is stored under this name, or it cannot be read.
    Q_INVOKABLE QString read(const QString &name);
    Q_INVOKABLE bool write(const QString &name, const QString &text);
};
