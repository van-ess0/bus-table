// SecureVault on Sailfish OS: an owner-only collection in the encrypted storage
// of Sailfish Secrets, unlocked together with the device. Needs the Sailjail
// permission "Secrets". Requests are synchronous: they are quick and rare.
#include <QCoreApplication>
#include <QtDebug>

#include <Secrets/createcollectionrequest.h>
#include <Secrets/deletesecretrequest.h>
#include <Secrets/result.h>
#include <Secrets/secret.h>
#include <Secrets/secretmanager.h>
#include <Secrets/storedsecretrequest.h>
#include <Secrets/storesecretrequest.h>

#include "securevault.h"

using namespace Sailfish::Secrets;

namespace
{

// Collection names are shared by all apps; the plugin accepts up to 31
// letters and digits.
const char *const collection = "iogithubvaness0bustable";

SecretManager *manager()
{
    static SecretManager *instance = new SecretManager(qApp);
    return instance;
}

Secret::Identifier identifier(const QString &name)
{
    return Secret::Identifier(name, QLatin1String(collection),
                              SecretManager::DefaultEncryptedStoragePluginName);
}

Result run(Request &request)
{
    request.setManager(manager());
    request.startRequest();
    request.waitForFinished();
    return request.result();
}

bool createCollection()
{
    CreateCollectionRequest request;
    request.setCollectionName(QLatin1String(collection));
    request.setAccessControlMode(SecretManager::OwnerOnlyMode);
    request.setCollectionLockType(CreateCollectionRequest::DeviceLock);
    request.setDeviceLockUnlockSemantic(SecretManager::DeviceLockKeepUnlocked);
    request.setStoragePluginName(SecretManager::DefaultEncryptedStoragePluginName);
    request.setEncryptionPluginName(SecretManager::DefaultEncryptedStoragePluginName);
    request.setUserInteractionMode(SecretManager::SystemInteraction);
    const Result result = run(request);
    if (result.code() == Result::Succeeded ||
        result.errorCode() == Result::CollectionAlreadyExistsError)
        return true;
    qWarning("Sailfish Secrets: cannot create the collection: %s",
             qPrintable(result.errorMessage()));
    return false;
}

Result store(const QString &name, const QByteArray &data)
{
    Secret secret(identifier(name));
    secret.setType(Secret::TypeBlob);
    secret.setData(data);

    StoreSecretRequest request;
    request.setSecretStorageType(StoreSecretRequest::CollectionSecret);
    request.setUserInteractionMode(SecretManager::SystemInteraction);
    request.setSecret(secret);
    return run(request);
}

Result erase(const QString &name)
{
    DeleteSecretRequest request;
    request.setIdentifier(identifier(name));
    request.setUserInteractionMode(SecretManager::SystemInteraction);
    return run(request);
}

} // namespace

QString SecureVault::read(const QString &name)
{
    StoredSecretRequest request;
    request.setIdentifier(identifier(name));
    request.setUserInteractionMode(SecretManager::SystemInteraction);
    const Result result = run(request);
    if (result.code() != Result::Succeeded) {
        qWarning("Sailfish Secrets: cannot read an account: %s", qPrintable(result.errorMessage()));
        return QString();
    }
    return QString::fromUtf8(request.secret().data());
}

bool SecureVault::write(const QString &name, const QString &text)
{
    if (!createCollection())
        return false;
    Result result = store(name, text.toUtf8());
    if (result.code() != Result::Succeeded) {
        // A stored secret cannot be overwritten, only replaced.
        const QString previous = read(name);
        if (!previous.isEmpty() && erase(name).code() == Result::Succeeded) {
            result = store(name, text.toUtf8());
            if (result.code() != Result::Succeeded)
                store(name, previous.toUtf8());
        }
    }
    if (result.code() != Result::Succeeded) {
        qWarning("Sailfish Secrets: cannot store an account: %s",
                 qPrintable(result.errorMessage()));
        return false;
    }
    return true;
}
