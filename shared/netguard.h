// Keeps a request, and the credentials in its headers, on the server it was sent to,
// and tells Transitous who is asking.
// Used by both applications. Builds with Qt 5.6 (Sailfish OS) and Qt 6.
#pragma once

#include <QCoreApplication>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QUrl>

class GuardedNetworkAccessManager : public QNetworkAccessManager
{
  public:
    explicit GuardedNetworkAccessManager(QObject *parent = nullptr) : QNetworkAccessManager(parent)
    {
    }

  protected:
    QNetworkReply *createRequest(Operation operation, const QNetworkRequest &original,
                                 QIODevice *data) override
    {
        QNetworkRequest request(original);
#if QT_VERSION >= QT_VERSION_CHECK(5, 9, 0)
        // Qt follows redirects itself: let it only stay on the same server.
        request.setAttribute(QNetworkRequest::RedirectPolicyAttribute,
                             QNetworkRequest::SameOriginRedirectPolicy);
#endif
        // Older Qt's XMLHttpRequest follows redirects by asking for a new request
        // with the old headers. core/http.js names the server it meant in this
        // header, which is checked here and never sent.
        const QByteArray header("X-Bustable-Origin");
        const QByteArray origin = request.rawHeader(header);
        if (!origin.isEmpty()) {
            request.setRawHeader(header, QByteArray());
            if (!sameOrigin(QUrl(QString::fromLatin1(origin)), request.url()))
                request.setUrl(QUrl()); // fails without contacting anyone
        }
        // The usage policy of Transitous asks for the app, its version and a contact,
        // which XMLHttpRequest does not let a script set.
        if (request.url().host() == QLatin1String("api.transitous.org"))
            request.setHeader(QNetworkRequest::UserAgentHeader,
                              QStringLiteral("bustable/%1 (https://github.com/van-ess0/bus-table)")
                                  .arg(QCoreApplication::applicationVersion()));
        return QNetworkAccessManager::createRequest(operation, request, data);
    }

  private:
    static bool sameOrigin(const QUrl &a, const QUrl &b)
    {
        const int standard = a.scheme() == QLatin1String("https") ? 443 : 80;
        return a.scheme() == b.scheme() && a.host().compare(b.host(), Qt::CaseInsensitive) == 0 &&
               a.port(standard) == b.port(standard);
    }
};
