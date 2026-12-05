#include <QGuiApplication>
#include <QNetworkAccessManager>
#include <QQmlContext>
#include <QQmlEngine>
#include <QQmlNetworkAccessManagerFactory>
#include <QQuickView>
#include <QScopedPointer>

#include <sailfishapp.h>

#include "netguard.h"
#include "securevault.h"

namespace
{

// Qt 5.6 answers every request with a disabled reply once bearer management has
// decided, after a connectivity change, that there is no network. Keep trying:
// a real outage still shows up as a network error.
class AlwaysTryingNetworkFactory : public QQmlNetworkAccessManagerFactory
{
  public:
    QNetworkAccessManager *create(QObject *parent) override
    {
        auto *manager = new GuardedNetworkAccessManager(parent);
        manager->setNetworkAccessible(QNetworkAccessManager::Accessible);
        QObject::connect(manager, &QNetworkAccessManager::networkAccessibleChanged, manager,
                         [manager](QNetworkAccessManager::NetworkAccessibility accessible) {
                             if (accessible == QNetworkAccessManager::NotAccessible)
                                 manager->setNetworkAccessible(QNetworkAccessManager::Accessible);
                         });
        return manager;
    }
};

} // namespace

int main(int argc, char *argv[])
{
    QScopedPointer<QGuiApplication> app(SailfishApp::application(argc, argv));
    // Must match the [X-Sailjail] section of the .desktop file: these decide
    // the data path the sandbox allows.
    app->setOrganizationName(QStringLiteral("io.github.van_ess0"));
    app->setApplicationName(QStringLiteral("harbour-bustable"));
    app->setApplicationVersion(QStringLiteral(APP_VERSION));

    AlwaysTryingNetworkFactory network;
    SecureVault vault;
    QScopedPointer<QQuickView> view(SailfishApp::createView());
    view->engine()->setNetworkAccessManagerFactory(&network);
    view->rootContext()->setContextProperty(QStringLiteral("secureVault"), &vault);
    // The installed tree mirrors the repository, so relative imports of
    // core/ and drivers/ work in both.
    view->setSource(SailfishApp::pathTo(QStringLiteral("sailfish/qml/harbour-bustable.qml")));
    view->show();
    return app->exec();
}
