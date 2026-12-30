#ifndef ASYNCMAILMESSAGELISTMODEL_H
#define ASYNCMAILMESSAGELISTMODEL_H

#include <QAbstractListModel>
#include <QDateTime>
#include <QThread>
#include <QVariant>
#include <QVector>

class MailMessageWorker : public QObject
{
    Q_OBJECT

public:
    explicit MailMessageWorker(QObject *parent = nullptr);

public slots:
    void loadFolder(quint64 folderId);
    void loadMessage(quint64 messageId, int index);

signals:
    void folderLoaded(quint64 folderId, const QVector<QVariantMap> &messages);
    void messageLoaded(int index, const QVariantMap &message);
    void loadFailed(const QString &error);
};

class AsyncMailMessageListModel : public QAbstractListModel
{
    Q_OBJECT
    Q_PROPERTY(bool loading READ loading NOTIFY loadingChanged)
    Q_PROPERTY(bool canFetchMore READ canFetchMore NOTIFY canFetchMoreChanged)
    Q_PROPERTY(int folderId READ folderId WRITE setFolderId NOTIFY folderIdChanged)

public:
    enum Roles {
        MessageIdRole = Qt::UserRole + 1,
        SubjectRole,
        SenderRole,
        SenderDisplayNameRole,
        SenderEmailAddressRole,
        TimeStampRole,
        ReadStatusRole,
        NumberOfAttachmentsRole,
        ListOfAttachmentsRole,
        BodyRole,
        QuotedBodyRole,
        RecipientsRole,
        CcRole,
        BccRole,
        SelectedRole
    };
    Q_ENUM(Roles)

    explicit AsyncMailMessageListModel(QObject *parent = nullptr);
    ~AsyncMailMessageListModel() override;

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    bool loading() const;
    bool canFetchMore() const;
    int folderId() const;

    Q_INVOKABLE void setFolderId(int folderId);
    Q_INVOKABLE void selectMessage(int index);
    Q_INVOKABLE void deSelectMessage(int index);
    Q_INVOKABLE void refresh();
    Q_INVOKABLE QVariantMap getMessage(int index) const;
    Q_INVOKABLE void requestFullMessage(int index);

signals:
    void loadingChanged();
    void canFetchMoreChanged();
    void folderIdChanged();
    void fullMessageLoaded(int index);

private slots:
    void onFolderLoaded(quint64 folderId, const QVector<QVariantMap> &messages);
    void onMessageLoaded(int index, const QVariantMap &message);

private:
    void startWorker();

    QVector<QVariantMap> m_messages;
    bool m_loading = false;
    bool m_canFetchMore = false;
    int m_folderId = 0;
    QThread m_workerThread;
    MailMessageWorker *m_worker = nullptr;
};

#endif // ASYNCMAILMESSAGELISTMODEL_H
