#include "asyncmailmessagelistmodel.h"

#include <qmailid.h>
#include <qmailmessage.h>
#include <qmailmessagekey.h>
#include <qmailmessagesortkey.h>
#include <qmailstore.h>
#include <QTextDocument>

namespace {

QString addressString(const QMailAddress &address)
{
    return address.address();
}

QString addressDisplay(const QMailAddress &address)
{
    if (!address.name().isEmpty()) {
        return address.name();
    }
    return address.address();
}

QStringList addressesToStringList(const QList<QMailAddress> &addresses)
{
    QStringList result;
    result.reserve(addresses.size());
    for (const QMailAddress &address : addresses) {
        result.append(address.toString());
    }
    return result;
}

QString messageBodyText(const QMailMessage &message)
{
    const QMailMessageContentType contentType = message.contentType();
    if (contentType.type().toLower() == QLatin1String("text")
        && contentType.subType().toLower() == QLatin1String("html")) {
        QTextDocument doc;
        doc.setHtml(message.body().data());
        return doc.toPlainText();
    }

    const QMailMessagePartContainer *container = &message;
    if (message.hasBody()) {
        return message.body().data();
    }

    // Try to find a text/plain part
    for (uint i = 0; i < container->partCount(); ++i) {
        const QMailMessagePart &part = container->partAt(i);
        const QMailMessageContentType partType = part.contentType();
        if (partType.type().toLower() == QLatin1String("text")
            && partType.subType().toLower() == QLatin1String("plain")) {
            return part.body().data();
        }
    }
    // Fallback to HTML part rendered to plain text
    for (uint i = 0; i < container->partCount(); ++i) {
        const QMailMessagePart &part = container->partAt(i);
        const QMailMessageContentType partType = part.contentType();
        if (partType.type().toLower() == QLatin1String("text")
            && partType.subType().toLower() == QLatin1String("html")) {
            QTextDocument doc;
            doc.setHtml(part.body().data());
            return doc.toPlainText();
        }
    }
    return message.body().data();
}

QString messageBodyHtml(const QMailMessage &message)
{
    const QMailMessageContentType contentType = message.contentType();
    if (contentType.type().toLower() == QLatin1String("text")
        && contentType.subType().toLower() == QLatin1String("html")) {
        return message.body().data();
    }

    for (uint i = 0; i < message.partCount(); ++i) {
        const QMailMessagePart &part = message.partAt(i);
        const QMailMessageContentType partType = part.contentType();
        if (partType.type().toLower() == QLatin1String("text")
            && partType.subType().toLower() == QLatin1String("html")) {
            return part.body().data();
        }
    }
    return QString();
}

QStringList attachmentList(const QMailMessage &message)
{
    QStringList attachments;
    const QList<QMailMessagePart::Location> locations = message.findAttachmentLocations();
    attachments.reserve(locations.size());
    for (const QMailMessagePart::Location &location : locations) {
        attachments.append(location.toString(true));
    }
    return attachments;
}

QVariantMap metaDataToMap(const QMailMessageMetaData &meta)
{
    QVariantMap map;
    const QMailAddress from = meta.from();
    map.insert(QStringLiteral("messageId"), QVariant::fromValue(static_cast<quint64>(meta.id().toULongLong())));
    map.insert(QStringLiteral("subject"), meta.subject());
    map.insert(QStringLiteral("sender"), from.toString());
    map.insert(QStringLiteral("senderDisplayName"), addressDisplay(from));
    map.insert(QStringLiteral("senderEmailAddress"), addressString(from));
    map.insert(QStringLiteral("timeStamp"), meta.date().toLocalTime().toString(QStringLiteral("dd.MM.yyyy hh:mm")));
    map.insert(QStringLiteral("readStatus"), (meta.status() & QMailMessage::Read) != 0);
    map.insert(QStringLiteral("numberOfAttachments"), (meta.status() & QMailMessageMetaData::HasAttachments) ? 1 : 0);
    map.insert(QStringLiteral("listOfAttachments"), QStringList());
    map.insert(QStringLiteral("body"), QString());
    map.insert(QStringLiteral("quotedBody"), QString());
    map.insert(QStringLiteral("recipients"), QStringList());
    map.insert(QStringLiteral("cc"), QStringList());
    map.insert(QStringLiteral("bcc"), QStringList());
    map.insert(QStringLiteral("selected"), false);
    map.insert(QStringLiteral("fullLoaded"), false);
    return map;
}

QVariantMap fullMessageToMap(const QMailMessage &message, const QVariantMap &base)
{
    QVariantMap map = base;
    const QMailAddress from = message.from();
    map.insert(QStringLiteral("subject"), message.subject());
    map.insert(QStringLiteral("sender"), from.toString());
    map.insert(QStringLiteral("senderDisplayName"), addressDisplay(from));
    map.insert(QStringLiteral("senderEmailAddress"), addressString(from));
    map.insert(QStringLiteral("timeStamp"), message.date().toLocalTime().toString(QStringLiteral("dd.MM.yyyy hh:mm")));
    map.insert(QStringLiteral("readStatus"), (message.status() & QMailMessage::Read) != 0);
    map.insert(QStringLiteral("listOfAttachments"), attachmentList(message));
    map.insert(QStringLiteral("numberOfAttachments"), attachmentList(message).count());
    map.insert(QStringLiteral("body"), messageBodyText(message));
    map.insert(QStringLiteral("quotedBody"), messageBodyText(message));
    map.insert(QStringLiteral("recipients"), addressesToStringList(message.to()));
    map.insert(QStringLiteral("cc"), addressesToStringList(message.cc()));
    map.insert(QStringLiteral("bcc"), addressesToStringList(message.bcc()));
    map.insert(QStringLiteral("fullLoaded"), true);
    return map;
}

} // namespace

MailMessageWorker::MailMessageWorker(QObject *parent)
    : QObject(parent)
{
}

void MailMessageWorker::loadFolder(quint64 folderId)
{
    QMailStore *store = QMailStore::instance();
    if (!store) {
        emit loadFailed(QStringLiteral("No mail store"));
        return;
    }

    const QMailFolderId qFolderId(folderId);
    const QMailMessageKey key = QMailMessageKey::parentFolderId(qFolderId);
    const QMailMessageSortKey sortKey = QMailMessageSortKey::timeStamp(Qt::DescendingOrder);
    const QList<QMailMessageId> ids = store->queryMessages(key, sortKey);

    QVector<QVariantMap> messages;
    messages.reserve(ids.size());
    for (const QMailMessageId &id : ids) {
        const QMailMessageMetaData meta = store->messageMetaData(id);
        messages.append(metaDataToMap(meta));
    }

    emit folderLoaded(folderId, messages);
}

void MailMessageWorker::loadMessage(quint64 messageId, int index)
{
    QMailStore *store = QMailStore::instance();
    if (!store) {
        return;
    }

    const QMailMessageId qMessageId(messageId);
    const QMailMessage message(qMessageId);
    QVariantMap base;
    base.insert(QStringLiteral("messageId"), QVariant::fromValue(messageId));
    emit messageLoaded(index, fullMessageToMap(message, base));
}

AsyncMailMessageListModel::AsyncMailMessageListModel(QObject *parent)
    : QAbstractListModel(parent)
{
    startWorker();
}

AsyncMailMessageListModel::~AsyncMailMessageListModel()
{
    m_workerThread.quit();
    m_workerThread.wait();
}

int AsyncMailMessageListModel::rowCount(const QModelIndex &parent) const
{
    if (parent.isValid()) {
        return 0;
    }
    return m_messages.count();
}

QVariant AsyncMailMessageListModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_messages.count()) {
        return QVariant();
    }

    const QVariantMap &message = m_messages.at(index.row());
    switch (role) {
    case MessageIdRole:
        return message.value(QStringLiteral("messageId"));
    case SubjectRole:
        return message.value(QStringLiteral("subject"));
    case SenderRole:
        return message.value(QStringLiteral("sender"));
    case SenderDisplayNameRole:
        return message.value(QStringLiteral("senderDisplayName"));
    case SenderEmailAddressRole:
        return message.value(QStringLiteral("senderEmailAddress"));
    case TimeStampRole:
        return message.value(QStringLiteral("timeStamp"));
    case ReadStatusRole:
        return message.value(QStringLiteral("readStatus"));
    case NumberOfAttachmentsRole:
        return message.value(QStringLiteral("numberOfAttachments"));
    case ListOfAttachmentsRole:
        return message.value(QStringLiteral("listOfAttachments"));
    case BodyRole:
        return message.value(QStringLiteral("body"));
    case QuotedBodyRole:
        return message.value(QStringLiteral("quotedBody"));
    case RecipientsRole:
        return message.value(QStringLiteral("recipients"));
    case CcRole:
        return message.value(QStringLiteral("cc"));
    case BccRole:
        return message.value(QStringLiteral("bcc"));
    case SelectedRole:
        return message.value(QStringLiteral("selected"));
    default:
        return QVariant();
    }
}

QHash<int, QByteArray> AsyncMailMessageListModel::roleNames() const
{
    QHash<int, QByteArray> roles;
    roles.insert(MessageIdRole, "messageId");
    roles.insert(SubjectRole, "subject");
    roles.insert(SenderRole, "sender");
    roles.insert(SenderDisplayNameRole, "senderDisplayName");
    roles.insert(SenderEmailAddressRole, "senderEmailAddress");
    roles.insert(TimeStampRole, "timeStamp");
    roles.insert(ReadStatusRole, "readStatus");
    roles.insert(NumberOfAttachmentsRole, "numberOfAttachments");
    roles.insert(ListOfAttachmentsRole, "listOfAttachments");
    roles.insert(BodyRole, "body");
    roles.insert(QuotedBodyRole, "quotedBody");
    roles.insert(RecipientsRole, "recipients");
    roles.insert(CcRole, "cc");
    roles.insert(BccRole, "bcc");
    roles.insert(SelectedRole, "selected");
    return roles;
}

bool AsyncMailMessageListModel::loading() const
{
    return m_loading;
}

bool AsyncMailMessageListModel::canFetchMore() const
{
    return m_canFetchMore;
}

int AsyncMailMessageListModel::folderId() const
{
    return m_folderId;
}

void AsyncMailMessageListModel::setFolderId(int folderId)
{
    if (m_folderId == folderId && !m_messages.isEmpty()) {
        return;
    }
    m_folderId = folderId;
    emit folderIdChanged();
    refresh();
}

void AsyncMailMessageListModel::selectMessage(int index)
{
    if (index < 0 || index >= m_messages.count()) {
        return;
    }
    m_messages[index].insert(QStringLiteral("selected"), true);
    const QModelIndex modelIndex = createIndex(index, 0);
    emit dataChanged(modelIndex, modelIndex, {SelectedRole});
}

void AsyncMailMessageListModel::deSelectMessage(int index)
{
    if (index < 0 || index >= m_messages.count()) {
        return;
    }
    m_messages[index].insert(QStringLiteral("selected"), false);
    const QModelIndex modelIndex = createIndex(index, 0);
    emit dataChanged(modelIndex, modelIndex, {SelectedRole});
}

void AsyncMailMessageListModel::refresh()
{
    if (!m_worker) {
        return;
    }
    if (m_loading) {
        return;
    }
    m_loading = true;
    emit loadingChanged();

    const quint64 folderId = static_cast<quint64>(m_folderId);
    QMetaObject::invokeMethod(m_worker, "loadFolder", Qt::QueuedConnection,
                              Q_ARG(quint64, folderId));
}

QVariantMap AsyncMailMessageListModel::getMessage(int index) const
{
    if (index < 0 || index >= m_messages.count()) {
        return QVariantMap();
    }
    return m_messages.at(index);
}

void AsyncMailMessageListModel::requestFullMessage(int index)
{
    if (!m_worker || index < 0 || index >= m_messages.count()) {
        return;
    }
    const QVariantMap &message = m_messages.at(index);
    if (message.value(QStringLiteral("fullLoaded")).toBool()) {
        emit fullMessageLoaded(index);
        return;
    }

    const quint64 messageId = message.value(QStringLiteral("messageId")).toULongLong();
    QMetaObject::invokeMethod(m_worker, "loadMessage", Qt::QueuedConnection,
                              Q_ARG(quint64, messageId),
                              Q_ARG(int, index));
}

void AsyncMailMessageListModel::onFolderLoaded(quint64 folderId, const QVector<QVariantMap> &messages)
{
    if (static_cast<quint64>(m_folderId) != folderId) {
        return;
    }

    beginResetModel();
    m_messages = messages;
    endResetModel();

    m_loading = false;
    emit loadingChanged();
}

void AsyncMailMessageListModel::onMessageLoaded(int index, const QVariantMap &message)
{
    if (index < 0 || index >= m_messages.count()) {
        return;
    }

    m_messages[index] = message;
    const QModelIndex modelIndex = createIndex(index, 0);
    emit dataChanged(modelIndex, modelIndex);
    emit fullMessageLoaded(index);
}

void AsyncMailMessageListModel::startWorker()
{
    m_worker = new MailMessageWorker();
    m_worker->moveToThread(&m_workerThread);

    connect(&m_workerThread, &QThread::finished, m_worker, &QObject::deleteLater);
    connect(m_worker, &MailMessageWorker::folderLoaded, this, &AsyncMailMessageListModel::onFolderLoaded);
    connect(m_worker, &MailMessageWorker::messageLoaded, this, &AsyncMailMessageListModel::onMessageLoaded);

    m_workerThread.start();
}
