
#include <QCoreApplication>
#include <mdconfitem.h>
#include <qmailstore.h>

class NotificationApp : public QCoreApplication {
    Q_OBJECT
public:
    NotificationApp(int argc, char** argv);
private slots:
    void messagesAdded(const QMailMessageIdList& ids);
    void valueChanged();

private:
    MDConfItem* mSetting;
};
